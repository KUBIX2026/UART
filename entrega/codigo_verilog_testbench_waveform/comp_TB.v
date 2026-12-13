`timescale 1ns/1ps
// Testbench de comp (W = 8, VALOR = 233 = CPB-1).
module comp_TB;
    reg  [7:0] IN;
    wire       EQ;
    integer    i, errores = 0;

    comp dut (.IN(IN), .EQ(EQ));

    initial begin
        $dumpfile("comp_TB.vcd");
        $dumpvars(0, comp_TB);
        for (i = 228; i <= 238; i = i + 1) begin
            IN = i;
            #10;
            if (EQ !== (i == 233)) begin
                $display("ERROR: IN=%0d EQ=%b", IN, EQ);
                errores = errores + 1;
            end
        end
        IN = 0;   #10;
        IN = 255; #10;
        if (errores == 0) $display("comp_TB: OK");
        else              $display("comp_TB: %0d errores", errores);
        $finish;
    end
endmodule
