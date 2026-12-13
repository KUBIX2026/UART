// uart_tx: transmisor UART 8N1.
// Envia DATA_IN por TX: bit de inicio, 8 bits de datos (LSB primero) y bit de parada.
// CPB = ciclos de reloj por bit = 27 MHz / 115200 ~ 234.
module uart_tx #(
    parameter CPB = 234
) (
    input        CLK,
    input        RST,
    input        INIT_T,
    input  [7:0] DATA_IN,
    output       TX,
    output       BUSY,
    output       DONE_T
);
    localparam WC = $clog2(CPB);

    wire          RST_C, INC_C, RST_B, INC_B, LOAD, Z, B;
    wire [1:0]    SEL_TX;
    wire [WC-1:0] count_clk;
    wire [2:0]    bit_idx;
    wire [7:0]    data_q;

    ctrl_tx ctrl (
        .CLK(CLK), .RST(RST), .INIT_T(INIT_T), .Z(Z), .B(B),
        .RST_C(RST_C), .INC_C(INC_C), .RST_B(RST_B), .INC_B(INC_B),
        .LOAD(LOAD), .SEL_TX(SEL_TX), .BUSY(BUSY), .DONE_T(DONE_T)
    );

    count_clk #(.W(WC)) cnt_clk (
        .CLK(CLK), .RST_C(RST_C), .INC_C(INC_C), .count_clk(count_clk)
    );

    comp #(.W(WC), .VALOR(CPB-1)) comp_c (.IN(count_clk), .EQ(Z));

    count_bit cnt_bit (
        .CLK(CLK), .RST_B(RST_B), .INC_B(INC_B), .bit_idx(bit_idx)
    );

    comp #(.W(3), .VALOR(7)) comp_b (.IN(bit_idx), .EQ(B));

    data_reg dreg (
        .CLK(CLK), .RST(RST), .LOAD(LOAD), .DATA_IN(DATA_IN), .data_reg(data_q)
    );

    mux_tx mux (
        .SEL_TX(SEL_TX), .data_reg(data_q), .bit_idx(bit_idx), .TX(TX)
    );
endmodule
