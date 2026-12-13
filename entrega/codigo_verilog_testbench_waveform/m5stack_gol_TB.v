`timescale 1ns/1ps
// Testbench del diseno completo (m5stack_gol).
// Presiona KEY_N y recibe por TX las dos primeras tramas de la animacion.
// Compara cada byte recibido con frames.hex.
module m5stack_gol_TB;
    localparam CPB     = 234;
    localparam N_BYTES = 20;          // dos tramas de 10 bytes (enumerar y cambiar modo)
    reg        CLK = 0, RST = 1, KEY_N = 1;
    wire       TX;
    reg  [7:0] rx_byte;
    reg [10:0] rom [0:511];
    integer    i, k, errores = 0;

    m5stack_gol dut (.CLK(CLK), .RST(RST), .KEY_N(KEY_N), .TX(TX));

    always #18.518 CLK = ~CLK;

    task recibir(output [7:0] dato);
        begin
            @(negedge TX);
            repeat (CPB/2) @(posedge CLK);
            for (k = 0; k < 8; k = k + 1) begin
                repeat (CPB) @(posedge CLK);
                dato[k] = TX;
            end
            repeat (CPB) @(posedge CLK);
            if (TX !== 1'b1) begin $display("ERROR: bit de parada"); errores = errores + 1; end
        end
    endtask

    initial begin
        $readmemh("frames.hex", rom);
        $dumpfile("m5stack_gol_TB.vcd");
        $dumpvars(0, m5stack_gol_TB);
        repeat (3) @(negedge CLK); RST = 0;
        repeat (10) @(negedge CLK);
        fork
            begin KEY_N = 0; repeat (5) @(negedge CLK); KEY_N = 1; end   // presiona el boton
        join_none
        for (i = 0; i < N_BYTES; i = i + 1) begin
            recibir(rx_byte);
            if (rx_byte !== rom[i][7:0]) begin
                $display("ERROR byte %0d: recibido %h esperado %h", i, rx_byte, rom[i][7:0]);
                errores = errores + 1;
            end else
                $display("byte %2d: %h%s", i, rx_byte, rom[i][8] ? "  <- fin de trama" : "");
        end
        repeat (100) @(negedge CLK);
        if (errores == 0) $display("m5stack_gol_TB: OK");
        else              $display("m5stack_gol_TB: %0d errores", errores);
        $finish;
    end
endmodule
