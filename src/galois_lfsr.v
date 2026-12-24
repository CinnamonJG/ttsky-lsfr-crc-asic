`timescale 1ns/1ps
`default_nettype none

module galois_lfsr (
    input wire clk,
    input wire rst_n,
    input wire [7:0] seed,
    input wire load_seed,
    input wire shift_en,
    output reg [7:0] q
);

    localparam [7:0] POLY = 8'h1D;

    always @(posedge clk) begin

        // TODO 1: Reset to 0x01
        if (!rst_n) begin
            q <= 8'b00000001;
        end

        // TODO 2: Load the external seed
        // If seed is zero, load 0x01 instead
        else if (load_seed == 1) begin
            if (seed == 8'h00)
                q <= 8'h01;
            else
                q <= seed;
        end
            
        // TODO 3: If shifting is enabled,
        // perform the Galois LFSR operation
        else if (shift_en == 1) begin
            if (q[7])
                q <= (q << 1) ^ POLY;
            else
                q <= q << 1;
        end 
        // TODO 4: Otherwise, retain the current state

    end

endmodule