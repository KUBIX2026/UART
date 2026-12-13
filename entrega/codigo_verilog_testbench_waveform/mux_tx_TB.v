`timescale 1ns/1ps
// Testbench de mux_tx: las tres entradas del multiplexor.
module mux_tx_TB;
    reg  [1:0] SEL_TX = 0;
    reg  [7:0] data_reg = 8'b1011_0010;
    reg  [2:0] bit_idx = 0;
    wire       TX;
    integer    i, errores = 0;

    mux_tx dut (.SEL_TX(SEL_TX), .data_reg(data_reg), .bit_idx(bit_idx), .TX(TX));

    initial begin
        $dumpfile("mux_tx_TB.vcd");
        $dumpvars(0, mux_tx_TB);
        SEL_TX = 0; #10;
        if (TX !== 1'b1) begin $display("ERROR: SEL_TX=0"); errores = errores + 1; end
        SEL_TX = 1; #10;
        if (TX !== 1'b0) begin $display("ERROR: SEL_TX=1"); errores = errores + 1; end
        SEL_TX = 2;
        for (i = 0; i < 8; i = i + 1) begin
            bit_idx = i; #10;
            if (TX !== data_reg[i]) begin
                $display("ERROR: bit_idx=%0d TX=%b", i, TX); errores = errores + 1;
            end
        end
        SEL_TX = 3; #10;
        if (TX !== 1'b1) begin $display("ERROR: SEL_TX=3"); errores = errores + 1; end
        if (errores == 0) $display("mux_tx_TB: OK");
        else              $display("mux_tx_TB: %0d errores", errores);
        $finish;
    end
endmodule
