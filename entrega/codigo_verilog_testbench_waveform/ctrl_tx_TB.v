`timescale 1ns/1ps
// Testbench de ctrl_tx: recorre IDLE -> START -> DATA -> STOP -> DONE -> IDLE
// generando Z y B a mano, y revisa SEL_TX, BUSY y DONE_T en cada estado.
module ctrl_tx_TB;
    reg        CLK = 0, RST = 1, INIT_T = 0, Z = 0, B = 0;
    wire       RST_C, INC_C, RST_B, INC_B, LOAD, BUSY, DONE_T;
    wire [1:0] SEL_TX;
    integer    i, errores = 0;

    ctrl_tx dut (
        .CLK(CLK), .RST(RST), .INIT_T(INIT_T), .Z(Z), .B(B),
        .RST_C(RST_C), .INC_C(INC_C), .RST_B(RST_B), .INC_B(INC_B),
        .LOAD(LOAD), .SEL_TX(SEL_TX), .BUSY(BUSY), .DONE_T(DONE_T)
    );

    always #18.518 CLK = ~CLK;

    task revisar(input [1:0] sel, input busy, input done, input [127:0] nombre);
        if (SEL_TX !== sel || BUSY !== busy || DONE_T !== done) begin
            $display("ERROR en %0s: SEL_TX=%0d BUSY=%b DONE_T=%b", nombre, SEL_TX, BUSY, DONE_T);
            errores = errores + 1;
        end
    endtask

    // fin de un bit: Z = 1 durante un ciclo
    task fin_bit;
        begin
            repeat (3) @(negedge CLK);
            Z = 1; @(negedge CLK); Z = 0;
        end
    endtask

    initial begin
        $dumpfile("ctrl_tx_TB.vcd");
        $dumpvars(0, ctrl_tx_TB);
        @(negedge CLK); RST = 0;
        @(negedge CLK); revisar(0, 0, 0, "IDLE");
        INIT_T = 1; #1;
        if (LOAD !== 1'b1) begin $display("ERROR: LOAD"); errores = errores + 1; end
        @(negedge CLK); INIT_T = 0;
        revisar(1, 1, 0, "START");
        fin_bit;
        for (i = 0; i < 8; i = i + 1) begin
            revisar(2, 1, 0, "DATA");
            B = (i == 7);
            fin_bit;
        end
        B = 0;
        revisar(0, 1, 0, "STOP");
        fin_bit;
        revisar(0, 1, 1, "DONE");
        @(negedge CLK);
        revisar(0, 0, 0, "IDLE");
        repeat (3) @(negedge CLK);
        if (errores == 0) $display("ctrl_tx_TB: OK");
        else              $display("ctrl_tx_TB: %0d errores", errores);
        $finish;
    end
endmodule
