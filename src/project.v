/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`timescale 1ns/1ps
`default_nettype none

module tt_um_cinnamonjg_lfsr_crc (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  // All output pins must be assigned. If not used, assign to 0.
  lfsr_crc_ctrl inst (
      .clk(clk),
      .rst_n(rst_n),
      .ena(ena),
      .cmd(uio_in[2:0]),
      .data_bus(ui_in),
      .q(uo_out)
  );
  assign uio_out = 8'b0;
  assign uio_oe  = 8'b0;

  wire _unused = &{uio_in[7:3], 1'b0};

endmodule
