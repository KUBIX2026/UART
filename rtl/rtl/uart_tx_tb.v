// uart_tx_tb.v
// Testbench: el "procesador" escribe 3 bytes en el periferico y un
// receptor de prueba lee la linea TX y revisa que lleguen bien.
//
// Simular con Icarus Verilog:
//   iverilog -o sim uart_tx_tb.v peripheral_uart.v uart_tx.v
//   vvp sim
//   gtkwave uart_tx_tb.vcd     (para ver las senales)

`timescale 1ns/1ps

module uart_tx_tb;
    localparam CLK_FREQ = 27_000_000;
    localparam BAUD     = 115_200;
    localparam CPB      = CLK_FREQ / BAUD;
    localparam T_CLK    = 37.037;             // periodo de 27 MHz (ns)

    reg         clk = 0, rst = 1;
    reg         cs = 0, rd = 0, wr = 0;
    reg  [4:0]  addr = 0;
    reg  [31:0] d_in = 0;
    wire [31:0] d_out;
    wire        tx;

    integer errores = 0;

    peripheral_uart #(.CLK_FREQ(CLK_FREQ), .BAUD(BAUD)) dut (
        .clk(clk), .rst(rst), .cs(cs), .rd(rd), .wr(wr),
        .addr(addr), .d_in(d_in), .d_out(d_out), .uart_tx(tx)
    );

    always #(T_CLK/2) clk = ~clk;

    // ---- Tareas que imitan al procesador ----
    task escribir(input [4:0] a, input [31:0] d);
        begin
            @(negedge clk); cs = 1; wr = 1; addr = a; d_in = d;
            @(negedge clk); cs = 0; wr = 0;
        end
    endtask

    task leer_status(output [31:0] d);
        begin
            @(negedge clk); cs = 1; rd = 1; addr = 5'h04;
            #1 d = d_out;
            @(negedge clk); cs = 0; rd = 0;
        end
    endtask

    task enviar(input [7:0] b);
        reg [31:0] st;
        begin
            st = 1;
            while (st[0]) leer_status(st);   // esperar a que no este ocupado
            escribir(5'h00, {24'b0, b});
        end
    endtask

    // ---- Receptor de prueba: lee TX en la mitad de cada bit ----
    task recibir(input [7:0] esperado);
        reg [7:0] b;
        integer i;
        begin
            @(negedge tx);                        // bit de inicio
            repeat (CPB/2) @(posedge clk);
            if (tx !== 1'b0) begin
                $display("ERROR: bit de inicio invalido"); errores = errores + 1;
            end
            for (i = 0; i < 8; i = i + 1) begin
                repeat (CPB) @(posedge clk);
                b[i] = tx;                        // LSB primero
            end
            repeat (CPB) @(posedge clk);
            if (tx !== 1'b1) begin
                $display("ERROR: bit de parada invalido"); errores = errores + 1;
            end
            if (b === esperado)
                $display("OK    recibido 0x%02h", b);
            else begin
                $display("ERROR recibido 0x%02h, esperado 0x%02h", b, esperado);
                errores = errores + 1;
            end
        end
    endtask

    // ---- Prueba: trama de "limpiar pantalla" de la M5Stack ----
    // AA 55 03 00 01 E4 E5 55 AA  (los 3 primeros bytes bastan para probar)
    initial begin
        $dumpfile("uart_tx_tb.vcd");
        $dumpvars(0, uart_tx_tb);

        repeat (5) @(posedge clk); rst = 0;

        fork
            begin
                enviar(8'hAA);
                enviar(8'h55);
                enviar(8'h03);
            end
            begin
                recibir(8'hAA);
                recibir(8'h55);
                recibir(8'h03);
            end
        join

        if (tx !== 1'b1) begin
            $display("ERROR: la linea no quedo en reposo (1)"); errores = errores + 1;
        end

        if (errores == 0) $display("PRUEBA EXITOSA");
        else              $display("PRUEBA FALLIDA: %0d errores", errores);
        $finish;
    end
endmodule
