`timescale 1ns/1ps
// Testbench de data_reg: carga con LOAD y retencion del dato.
module data_reg_TB;
    reg        CLK = 0, RST = 1, LOAD = 0;
    reg  [7:0] DATA_IN = 8'h00;
    wire [7:0] data_reg;
    integer    errores = 0;

    data_reg dut (.CLK(CLK), .RST(RST), .LOAD(LOAD), .DATA_IN(DATA_IN), .data_reg(data_reg));

    always #18.518 CLK = ~CLK;

    task revisar(input [7:0] esperado);
        if (data_reg !== esperado) begin
            $display("ERROR: data_reg=%h esperado=%h", data_reg, esperado);
            errores = errores + 1;
        end
    endtask

    initial begin
        $dumpfile("data_reg_TB.vcd");
        $dumpvars(0, data_reg_TB);
        @(negedge CLK); revisar(8'h00);
        RST = 0;
        DATA_IN = 8'hAA; @(negedge CLK); revisar(8'h00);   // sin LOAD no carga
        LOAD = 1;        @(negedge CLK); revisar(8'hAA);
        LOAD = 0; DATA_IN = 8'h55; repeat (3) @(negedge CLK); revisar(8'hAA);
        LOAD = 1;        @(negedge CLK); revisar(8'h55);
        LOAD = 0; RST = 1; @(negedge CLK); revisar(8'h00);
        RST = 0; @(negedge CLK);
        if (errores == 0) $display("data_reg_TB: OK");
        else              $display("data_reg_TB: %0d errores", errores);
        $finish;
    end
endmodule
