`timescale 1ns/1ps
`default_nettype none

module lfsr_crc_ctrl (
    input wire clk,
    input wire rst_n,
    input wire ena,

    input wire [2:0] cmd,
    input wire [7:0] data_bus,

    output wire [7:0] q
);

    reg load_seed;
    reg load_poly;
    reg shift_en;
    reg crc_mode;

    // Command definitions
    localparam [2:0] CMD_HOLD      = 3'b000;
    localparam [2:0] CMD_LFSR_SEED = 3'b001;
    localparam [2:0] CMD_CRC_INIT  = 3'b010;
    localparam [2:0] CMD_LOAD_POLY = 3'b011;
    localparam [2:0] CMD_LFSR_STEP = 3'b100;
    localparam [2:0] CMD_CRC_STEP  = 3'b101;

    always @(*) begin

        // TODO 1: Set default control signals to zero
        load_seed = 1'b0;
        load_poly = 1'b0;
        shift_en = 1'b0;
        crc_mode = 1'b0;

        if (ena) begin

            case (cmd)

                // TODO 2: Decode each command
                // using the truth table above
                CMD_LFSR_SEED: begin
                    load_seed = 1'b1;
                end

                CMD_CRC_INIT: begin
                    load_seed = 1'b1;
                    crc_mode = 1'b1;
                end

                CMD_LOAD_POLY: begin
                    load_poly = 1'b1;
                end

                CMD_LFSR_STEP: begin
                    shift_en = 1'b1;
                end

                CMD_CRC_STEP: begin
                    shift_en = 1'b1;
                    crc_mode = 1'b1;
                end

                default: begin
                    // Hold state
                end

            endcase

        end

    end

    // TODO 3: Instantiate your existing galois_lfsr
    // Connect the decoded control signals
    // Use data_bus for both seed and poly_in
    // Use data_bus[0] for data_in

    galois_lfsr dut (
        .clk(clk),
        .rst_n(rst_n),
        .seed(data_bus),
        .load_seed(load_seed),
        .shift_en(shift_en),
        .poly_in(data_bus),
        .load_poly(load_poly),
        .q(q),
        .crc_mode(crc_mode),
        .data_in(data_bus[0])
    );

endmodule