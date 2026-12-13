// count_bit: contador de bits enviados (bit_idx de 0 a 7).
//   RST_B = 1 -> bit_idx = 0
//   INC_B = 1 -> bit_idx = bit_idx + 1
module count_bit (
    input            CLK,
    input            RST_B,
    input            INC_B,
    output reg [2:0] bit_idx
);
    always @(posedge CLK) begin
        if (RST_B)
            bit_idx <= 3'd0;
        else if (INC_B)
            bit_idx <= bit_idx + 3'd1;
    end
endmodule
