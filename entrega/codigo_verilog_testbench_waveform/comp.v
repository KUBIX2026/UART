// comp: comparador de igualdad.
// EQ = 1 cuando IN == VALOR.
// Se usa dos veces en uart_tx:
//   comp_c -> Z = (count_clk == CPB-1)  fin de un bit
//   comp_b -> B = (bit_idx   == 7)      ultimo bit de datos
module comp #(
    parameter W     = 8,     // ancho de la entrada
    parameter VALOR = 233    // CPB-1 por defecto
) (
    input  [W-1:0] IN,
    output         EQ
);
    assign EQ = (IN == VALOR);
endmodule
