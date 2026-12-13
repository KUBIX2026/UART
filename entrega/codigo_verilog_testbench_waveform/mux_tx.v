// mux_tx: multiplexor de la linea de salida TX.
//   SEL_TX = 0 -> TX = 1                  (reposo y bit de parada)
//   SEL_TX = 1 -> TX = 0                  (bit de inicio)
//   SEL_TX = 2 -> TX = data_reg[bit_idx]  (bits de datos)
module mux_tx (
    input      [1:0] SEL_TX,
    input      [7:0] data_reg,
    input      [2:0] bit_idx,
    output           TX
);
    assign TX = (SEL_TX == 2'd1) ? 1'b0 :
                (SEL_TX == 2'd2) ? data_reg[bit_idx] :
                                   1'b1;            // SEL_TX = 0 (y 3)
endmodule
