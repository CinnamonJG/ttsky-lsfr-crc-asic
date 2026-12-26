`timescale 1ns/1ps
`default_nettype none

module lfsr_crc_ctrl_tb;

    reg clk;
    reg rst_n;
    reg ena;
    reg [2:0] cmd;
    reg [7:0] data_bus;

    wire [7:0] q;

    reg [71:0] message;
    integer i;

    localparam [2:0] CMD_HOLD      = 3'b000;
    localparam [2:0] CMD_LFSR_SEED = 3'b001;
    localparam [2:0] CMD_CRC_INIT  = 3'b010;
    localparam [2:0] CMD_LOAD_POLY = 3'b011;
    localparam [2:0] CMD_LFSR_STEP = 3'b100;
    localparam [2:0] CMD_CRC_STEP  = 3'b101;

    lfsr_crc_ctrl dut (
        .clk(clk),
        .rst_n(rst_n),
        .ena(ena),
        .cmd(cmd),
        .data_bus(data_bus),
        .q(q)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task send_cmd;
        input [2:0] operation;
        input [7:0] data;

        begin
            @(negedge clk);

            cmd = operation;
            data_bus = data;

            @(posedge clk);
            #1;
        end
    endtask

    initial begin

        $dumpfile("/tmp/lfsr_crc_ctrl.vcd");
        $dumpvars(0, lfsr_crc_ctrl_tb);

        // Initialize inputs
        ena = 1;
        rst_n = 0;
        cmd = CMD_HOLD;
        data_bus = 8'h00;

        @(posedge clk);
        #1;

        if (q !== 8'h01)
            $fatal(1, "FAIL: Reset");

        @(negedge clk);
        rst_n = 1;

        $display("PASS: Reset");

        // Verify each command
        send_cmd(CMD_HOLD, 8'hFF);
        if (q !== 8'h01)
            $fatal(1, "FAIL: Hold command");
        $display("PASS: Hold command");

        send_cmd(CMD_LFSR_SEED, 8'h80);
        if (q !== 8'h80)
            $fatal(1, "FAIL: Seed command");
        $display("PASS: Seed command");

        // Load polynomial 0x07 (q should remain 0x80)
        send_cmd(CMD_LOAD_POLY, 8'h07);
        if (q !== 8'h80)
            $fatal(1, "FAIL: Load poly modified q");
        $display("PASS: Load poly command");

        // Step LFSR with polynomial 0x07 -> 0x07
        send_cmd(CMD_LFSR_STEP, 8'h00);
        if (q !== 8'h07)
            $fatal(1, "FAIL: LFSR step, expected 07, got %h", q);
        $display("PASS: LFSR step command");

        // Verify CRC-8 test vector ("123456789" -> 0xF4)
        send_cmd(CMD_CRC_INIT, 8'h07);
        send_cmd(CMD_CRC_INIT, 8'h00);
        if (q !== 8'h00)
            $fatal(1, "FAIL: CRC init, expected 00, got %h", q);

        message = "123456789";
        for (i = 71; i >= 0; i = i - 1) begin
            send_cmd(CMD_CRC_STEP, {7'b0, message[i]});
        end

        if (q !== 8'hF4)
            $fatal(1, "FAIL: CRC-8 test vector, expected F4, got %h", q);
        $display("PASS: CRC-8 test vector");

        // Verify enable handling
        @(negedge clk);
        ena = 0;

        send_cmd(CMD_LFSR_SEED, 8'hA5);
        if (q !== 8'hF4)
            $fatal(1, "FAIL: Seed accepted while ena=0, got %h", q);

        send_cmd(CMD_LFSR_STEP, 8'h00);
        if (q !== 8'hF4)
            $fatal(1, "FAIL: Step executed while ena=0, got %h", q);

        @(negedge clk);
        ena = 1;

        send_cmd(CMD_LFSR_SEED, 8'h80);
        if (q !== 8'h80)
            $fatal(1, "FAIL: Resume after ena=1 failed, got %h", q);
        $display("PASS: Enable handling");

        $display("PASS: All controller tests completed");

        $finish;

    end

endmodule