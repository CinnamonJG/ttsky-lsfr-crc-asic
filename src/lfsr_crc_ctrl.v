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


        if (ena) begin

            case (cmd)

                // TODO 2: Decode each command
                // using the truth table above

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

endmodule