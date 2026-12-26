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

    input wire crc_mode,
    input wire data_in,

    output reg [7:0] q
);

    reg [7:0] poly;
    wire feedback;

    //shared feedback equation
    assign feedback = q[7] ^ (crc_mode & data_in);

    always @(posedge clk) begin

        //Reset both registers
        //Unchanged from previous implementation
        if (!rst_n) begin
            poly <= 8'h1D;
            q <= 8'h01;
        end
        // Polynomial loading
        // Unchanged from previous implementation
        else if (load_poly == 1) begin
            if (poly_in[0] == 1)
                poly <= poly_in;
        end
        // Seed loading
        // Allow zero seed only in CRC mode
        else if (load_seed == 1) begin
            if (!crc_mode && seed == 8'h00)
                q <= 8'h01;
            else
                q <= seed;
        end

        // Shift enable
        // Handle zero-state recovery in LFSR mode
        // Use feedback instead of q[7] for the XOR condition
        else if (shift_en) begin
            if (!crc_mode && q == 8'h00)
                q <= 8'h01;
            else if (feedback)
                q <= (q << 1) ^ poly;
            else
                q <= q << 1;
        end


        // Otherwise retain both registers

    end

endmodule