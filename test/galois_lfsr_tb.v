`timescale 1ns/1ps
`default_nettype none

module galois_lfsr_tb;

    reg clk;
    reg rst_n;
    reg [7:0] seed;
    reg load_seed;
    reg shift_en;

    wire [7:0] q;

    reg [255:0] seen;
    reg [7:0] expected;
    reg [7:0] prev_q;
    integer i;

    reg [7:0] poly_in;
    reg load_poly;

    galois_lfsr dut (
        .clk(clk),
        .rst_n(rst_n),
        .seed(seed),
        .load_seed(load_seed),
        .shift_en(shift_en),
        .poly_in(poly_in),
        .load_poly(load_poly),
        .q(q)
    );

    // 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Galois LFSR reference model
    function [7:0] lfsr_next;
        input [7:0] state;
        input [7:0] polynomial;
        begin
            if (state[7])
                lfsr_next = (state << 1) ^ polynomial;
            else
                lfsr_next = state << 1;
        end
    endfunction

    initial begin

        // Initialize inputs
        seed = 8'h00;
        load_seed = 0;
        shift_en = 1;
        rst_n = 0;
        seen = 256'b0;
        poly_in = 8'h00;
        load_poly = 0;
        expected = 8'h01;

        $dumpfile("/tmp/galois_lfsr.vcd");
        $dumpvars(0, galois_lfsr_tb);

        // ==========================================
        // TEST 1: Maximal-length sequence
        // ==========================================

        @(posedge clk);
        #1;

        if (q !== 8'h01)
            $fatal(1, "FAIL: Incorrect reset state");

        @(negedge clk);
        rst_n = 1;

        seen[q] = 1'b1;
        expected = 8'h01;

        for (i = 1; i <= 254; i = i + 1) begin

            expected = lfsr_next(expected, 8'h1D);

            @(posedge clk);
            #1;

            if ((^q) === 1'bx)
                $fatal(1, "FAIL: Unknown state at cycle %0d", i);

            if (q == 8'h00)
                $fatal(1, "FAIL: Zero state at cycle %0d", i);

            if (seen[q] == 1'b1)
                $fatal(1, "FAIL: Repeated state %h at cycle %0d", q, i);

            if (q !== expected)
                $fatal(1, "FAIL: Cycle %0d, expected %h, got %h",
                       i, expected, q);

            seen[q] = 1'b1;

        end

        // Verify return to initial seed
        @(posedge clk);
        #1;

        if (q !== 8'h01)
            $fatal(1, "FAIL: Did not return to seed");

        $display("PASS: All 255 unique nonzero states verified");


        // ==========================================
        // TEST 2: Parallel seed loading
        // ==========================================

        @(negedge clk);

        seed = 8'h80;
        load_seed = 1;
        shift_en = 0;

        @(posedge clk);
        #1;

        if (q !== 8'h80)
            $fatal(1, "FAIL: Seed loading");

        $display("PASS: Parallel seed loading");


        // ==========================================
        // TEST 3: State retention
        // ==========================================

        @(negedge clk);

        seed = 8'h00;
        load_seed = 0;
        shift_en = 0;

        repeat (5) begin

            @(posedge clk);
            #1;

            if (q !== 8'h80)
                $fatal(1, "FAIL: q changed while disabled");

        end

        $display("PASS: State retained for 5 clock cycles");


        // ==========================================
        // TEST 4: Shift enable
        // ==========================================

        @(negedge clk);

        load_seed = 0;
        shift_en = 1;

        @(posedge clk);
        #1;

        if (q !== 8'h1D)
            $fatal(1, "FAIL: Shift enable, expected 1D, got %h", q);

        $display("PASS: Shift enable");


        // ==========================================
        // TEST 5: Seed-loading priority
        // ==========================================

        @(negedge clk);

        seed = 8'h5A;
        load_seed = 1;
        shift_en = 1;

        @(posedge clk);
        #1;

        if (q !== 8'h5A)
            $fatal(1, "FAIL: Seed-loading priority");

        $display("PASS: Seed-loading priority");


        // ==========================================
        // TEST 6: Zero-seed protection
        // ==========================================

        @(negedge clk);

        seed = 8'h00;
        load_seed = 1;
        shift_en = 0;

        @(posedge clk);
        #1;

        if (q !== 8'h01)
            $fatal(1, "FAIL: Zero-seed protection");

        // Verify shifting after zero-seed protection
        @(negedge clk);

        load_seed = 0;
        shift_en = 1;

        @(posedge clk);
        #1;

        if (q !== 8'h02)
            $fatal(1, "FAIL: Shift after zero-seed protection");

        $display("PASS: Zero-seed protection and recovery");


        // ==========================================
        // TEST 7: Pause and resume shifting
        // ==========================================

        @(negedge clk);

        seed = 8'hA5;
        load_seed = 1;
        shift_en = 0;

        @(posedge clk);
        #1;

        if (q !== 8'hA5)
            $fatal(1, "FAIL: Seed loading before pause");

        // Pause shifting
        @(negedge clk);

        load_seed = 0;
        shift_en = 0;

        repeat (2) begin

            @(posedge clk);
            #1;

            if (q !== 8'hA5)
                $fatal(1, "FAIL: State changed while paused");

        end

        // Resume shifting
        @(negedge clk);

        shift_en = 1;
        expected = 8'hA5;

        for (i = 1; i <= 16; i = i + 1) begin

            expected = lfsr_next(expected, 8'h1D);

            @(posedge clk);
            #1;

            if (q !== expected)
                $fatal(1, "FAIL: Resume shifting at cycle %0d", i);

        end

        $display("PASS: Pause and resume shifting");


        // ==========================================
        // TEST 8: Synchronous reset and reset priority
        // ==========================================

        @(negedge clk);

        prev_q = q;

        seed = 8'hFF;
        load_seed = 1;
        shift_en = 1;
        rst_n = 0;

        // Verify reset does not occur before rising edge
        #1;

        if (q !== prev_q)
            $fatal(1, "FAIL: Reset is not synchronous");

        // Verify reset overrides load and shift
        @(posedge clk);
        #1;

        if (q !== 8'h01)
            $fatal(1, "FAIL: Reset priority");

        $display("PASS: Synchronous reset and reset priority");


        // ==========================================
        // TEST 9: Post-reset recovery
        // ==========================================

        @(negedge clk);

        rst_n = 1;

        // load_seed and shift_en remain asserted
        @(posedge clk);
        #1;

        if (q !== 8'hFF)
            $fatal(1, "FAIL: Post-reset seed loading");

        $display("PASS: Post-reset recovery");


        // ==========================================
        // TEST 10: Polynomial configuration
        // ==========================================

        @(negedge clk);
        seed = 8'h80;
        load_seed = 1;
        load_poly = 0;
        shift_en = 0;

        @(posedge clk);
        #1;
        if (q !== 8'h80)
            $fatal(1, "FAIL: Test 10 seed load");

        @(negedge clk);
        load_seed = 0;
        poly_in = 8'h07;
        load_poly = 1;
        shift_en = 0;

        @(posedge clk);
        #1;
        if (q !== 8'h80)
            $fatal(1, "FAIL: q changed during polynomial configuration");

        @(negedge clk);
        load_poly = 0;
        shift_en = 1;

        @(posedge clk);
        #1;
        if (q !== 8'h07)
            $fatal(1, "FAIL: Test 10 shift after poly 0x07, expected 07, got %h", q);

        $display("PASS: Polynomial configuration");


        // ==========================================
        // TEST 11: Polynomial-loading priority
        // ==========================================

        @(negedge clk);
        seed = 8'h80;
        load_seed = 1;
        load_poly = 0;
        shift_en = 0;

        @(posedge clk);
        #1;
        if (q !== 8'h80)
            $fatal(1, "FAIL: Test 11 setup seed load");

        @(negedge clk);
        poly_in = 8'h0B;
        seed = 8'hA5;
        load_poly = 1;
        load_seed = 1;
        shift_en = 1;

        @(posedge clk);
        #1;
        if (q !== 8'h80)
            $fatal(1, "FAIL: Polynomial-loading priority");

        @(negedge clk);

        load_poly = 0;
        load_seed = 0;
        shift_en = 1;

        @(posedge clk);
        #1;

        if (q !== 8'h0B)
            $fatal(1, "FAIL: Incorrect polynomial, got %h", q);

        $display("PASS: Polynomial-loading priority");

        // ==========================================
        // TEST 12: Invalid zero polynomial
        // ==========================================

        @(negedge clk);
        seed = 8'h80;
        load_seed = 1;
        load_poly = 0;
        shift_en = 0;

        @(posedge clk);
        #1;
        if (q !== 8'h80)
            $fatal(1, "FAIL: Test 12 seed load");

        @(negedge clk);
        load_seed = 0;
        poly_in = 8'h00;
        load_poly = 1;
        shift_en = 0;

        @(posedge clk);
        #1;
        if (q !== 8'h80)
            $fatal(1, "FAIL: Test 12 state changed on zero poly");

        @(negedge clk);
        load_poly = 0;
        shift_en = 1;

        @(posedge clk);
        #1;
        if (q !== 8'h0B)
            $fatal(1, "FAIL: Invalid zero polynomial retained wrong poly, got %h", q);

        $display("PASS: Invalid zero polynomial rejected");


        // ==========================================
        // TEST 13: Invalid even polynomial
        // ==========================================

        @(negedge clk);
        seed = 8'h80;
        load_seed = 1;
        load_poly = 0;
        shift_en = 0;

        @(posedge clk);
        #1;
        if (q !== 8'h80)
            $fatal(1, "FAIL: Test 13 seed load");

        @(negedge clk);
        load_seed = 0;
        poly_in = 8'h02;
        load_poly = 1;
        shift_en = 0;

        @(posedge clk);
        #1;
        if (q !== 8'h80)
            $fatal(1, "FAIL: Test 13 state changed on even poly");

        @(negedge clk);
        load_poly = 0;
        shift_en = 1;

        @(posedge clk);
        #1;
        if (q !== 8'h0B)
            $fatal(1, "FAIL: Invalid even polynomial retained wrong poly, got %h", q);

        $display("PASS: Invalid even polynomial rejected");


        // ==========================================
        // TEST 14: Circular shift polynomial
        // ==========================================

        @(negedge clk);
        poly_in = 8'h01;
        load_poly = 1;
        load_seed = 0;
        shift_en = 0;

        @(posedge clk);
        #1;

        @(negedge clk);
        seed = 8'h01;
        load_poly = 0;
        load_seed = 1;
        shift_en = 0;

        @(posedge clk);
        #1;
        if (q !== 8'h01)
            $fatal(1, "FAIL: Test 14 seed load");

        @(negedge clk);
        load_seed = 0;
        load_poly = 0;
        shift_en = 1;

        expected = 8'h01;

        for (i = 1; i <= 8; i = i + 1) begin

            expected = lfsr_next(expected, 8'h01);

            @(posedge clk);
            #1;

            if (q !== expected)
                $fatal(1, "FAIL: Circular shift at cycle %0d", i);

        end

        if (q !== 8'h01)
            $fatal(1, "FAIL: Incorrect circular shift period");

        $display("PASS: Circular shift polynomial");


        // ==========================================
        // TEST 15: Polynomial reset
        // ==========================================

        @(negedge clk);
        poly_in = 8'h07;
        load_poly = 1;
        load_seed = 0;
        shift_en = 0;
        rst_n = 0;

        @(posedge clk);
        #1;
        if (q !== 8'h01)
            $fatal(1, "FAIL: Test 15 reset state");

        @(negedge clk);
        rst_n = 1;
        load_poly = 0;
        seed = 8'h80;
        load_seed = 1;
        shift_en = 0;

        @(posedge clk);
        #1;
        if (q !== 8'h80)
            $fatal(1, "FAIL: Test 15 seed load");

        @(negedge clk);
        load_seed = 0;
        shift_en = 1;

        @(posedge clk);
        #1;
        if (q !== 8'h1D)
            $fatal(1, "FAIL: Test 15 polynomial reset, expected 1D, got %h", q);

        $display("PASS: Polynomial reset");


        // ==========================================
        // All tests complete
        // ==========================================

        $display("PASS: All 15 Galois LFSR tests passed");

        $finish;

    end

endmodule
