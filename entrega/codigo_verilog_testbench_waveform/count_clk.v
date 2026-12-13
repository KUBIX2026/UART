// count_clk: contador de baudios.
// Cuenta los ciclos de reloj que dura cada bit.
//   RST_C = 1 -> count_clk = 0
//   INC_C = 1 -> count_clk = count_clk + 1
module count_clk #(
    parameter W = 8
) (
    input              CLK,
    input              RST_C,
    input              INC_C,
    output reg [W-1:0] count_clk
);
    always @(posedge CLK) begin
        if (RST_C)
            count_clk <= 0;
        else if (INC_C)
            count_clk <= count_clk + 1'b1;
    end
endmodule
