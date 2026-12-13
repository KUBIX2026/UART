`timescale 1ns/1ps
// Testbench de count_clk: reinicio, incremento y retencion del valor.
module count_clk_TB;
    reg        CLK = 0, RST_C = 1, INC_C = 0;
    wire [7:0] count_clk;
    integer    errores = 0;

    count_clk dut (.CLK(CLK), .RST_C(RST_C), .INC_C(INC_C), .count_clk(count_clk));

    always #18.518 CLK = ~CLK;   // 27 MHz

    task revisar(input [7:0] esperado);
        if (count_clk !== esperado) begin
            $display("ERROR: count_clk=%0d esperado=%0d", count_clk, esperado);
            errores = errores + 1;
        end
    endtask

    initial begin
        $dumpfile("count_clk_TB.vcd");
        $dumpvars(0, count_clk_TB);
        @(negedge CLK); @(negedge CLK);
        revisar(0);
        RST_C = 0; INC_C = 1;          // cuenta 10 ciclos
        repeat (10) @(negedge CLK);
        revisar(10);
        INC_C = 0;                     // retiene el valor
        repeat (5) @(negedge CLK);
        revisar(10);
        INC_C = 1;                     // cuenta hasta 233
        repeat (223) @(negedge CLK);
        revisar(233);
        RST_C = 1;                     // reinicio tiene prioridad
        @(negedge CLK);
        revisar(0);
        RST_C = 0; INC_C = 0;
        repeat (3) @(negedge CLK);
        if (errores == 0) $display("count_clk_TB: OK");
        else              $display("count_clk_TB: %0d errores", errores);
        $finish;
    end
endmodule
