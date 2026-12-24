`timescale 1ns/1ps

module galois_lfsr_tb;

    reg clk;
    reg rst_n;
    wire [7:0] q;

    reg [255:0] seen;
    integer i;

    galois_lfsr dut (
        .clk(clk),
        .rst_n(rst_n),
        .q(q)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("/tmp/galois_lfsr.vcd");
        $dumpvars(0, galois_lfsr_tb);

        // 1. Initialize seen
        seen = 256'b0;

        // 2. Reset LFSR
        rst_n = 0;
        #10;
        rst_n = 1;

        // 3. Verify reset state
        if (q !== 8'd1) begin
            $fatal(1, "FAIL: Incorrect reset state");
        end

        // 4. Mark seed as visited
        seen[q] = 1'b1;


        // 5. Loop through the next 254 states
            // Wait for clock edge
            // Wait 1 ns
            // Check for unknown values
            // Check for zero
            // Check for repeated states
            // Mark state as visited

        for (i=1; i<=254; i=i+1) begin
            
            @(posedge clk);
            #1;

            if ((^q) === 1'bx) begin
                $fatal(1, "FAIL: Unknown state at cycle %0d", i);
            end

            if (q == 8'd0) begin
                $fatal(1, "FAIL: Zero state at cycle %0d", i);
            end

            if (seen[q] == 1'b1) begin
                $fatal(1, "FAIL: Repeated state %h at cycle %0d", q, i);
            end

            seen[q] = 1'b1;
        end

        // 6. Advance the final clock cycle
        @(posedge clk);
        #1;

        // 7. Verify return to seed
        if (q !== 8'd1) begin
            $fatal(1, "FAIL: Did not return to seed");
        end

        // 8. Print success message
        $display("PASS: All 255 unique nonzero states verified");

        $finish;
    end

endmodule