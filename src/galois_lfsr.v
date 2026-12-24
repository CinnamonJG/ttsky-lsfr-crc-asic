`default_nettype none

module galois_lfsr (
    input wire clk,
    input wire rst_n,
    output reg [7:0] q
);

    localparam [7:0] POLY = 8'h1D;

    always @(posedge clk) begin

        // TODO: Check for reset and initialize
        // the register to 0x01
        if (!rst_n) begin
            q <= 8'b00000001;
        end

        // TODO: If the outgoing MSB is 1,
        // shift left and XOR with POLY
        else if (q[7] == 1'b1) begin
            q <= (q << 1) ^ POLY;
        end


        // TODO: Otherwise, just shift left
        else begin
            q <= q << 1;
        end

    end

endmodule