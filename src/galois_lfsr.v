`timescale 1ns/1ps
`default_nettype none

module galois_lfsr (
    input wire clk,
    input wire rst_n,

    input wire [7:0] seed,
    input wire load_seed,
    input wire shift_en,

    input wire [7:0] poly_in,
    input wire load_poly,

    output reg [7:0] q
);

    reg [7:0] poly;

    always @(posedge clk) begin

        // TODO 1: Reset both q and poly
        if (!rst_n) begin
            poly <= 8'h1D;
            q <= 8'h01;
        end

        // TODO 2: Load polynomial if load_poly is asserted
        // Only accept masks with bit 0 equal to 1
        else if (load_poly == 1) begin
            if (poly_in[0] == 1)
                poly = poly_in;
        end

        // TODO 3: Load seed with zero-seed protection
        else if (load_seed == 1) begin
            if (seed == 8'h00)
                q <= 8'h01;
            else
                q <= seed;
        end
            
        // TODO 4: Advance the Galois LFSR
        // Use the polynomial register instead of
        // the original POLY constant
        else if (shift_en == 1) begin
            if (q[7])
                q <= (q << 1) ^ poly;
            else
                q <= q << 1;
        end 

        // TODO 5: Otherwise retain both registers

    end

endmodule