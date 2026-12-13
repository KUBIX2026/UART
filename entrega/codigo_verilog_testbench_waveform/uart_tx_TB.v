`timescale 1ns/1ps
// Testbench de uart_tx (CPB = 234, 27 MHz, 115200 baudios).
// Envia 0xAA, 0x55 y 0x3C. Un receptor de prueba muestrea TX en la mitad
// de cada bit y compara el byte recibido con el enviado.
module uart_tx_TB;
    localparam CPB = 234;
    reg        CLK = 0, RST = 1, INIT_T = 0;
    reg  [7:0] DATA_IN = 0;
    wire       TX, BUSY, DONE_T;
    reg  [7:0] rx_byte;
    integer    i, k, errores = 0;
    reg  [7:0] datos [0:2];

    uart_tx dut (
        .CLK(CLK), .RST(RST), .INIT_T(INIT_T), .DATA_IN(DATA_IN),
        .TX(TX), .BUSY(BUSY), .DONE_T(DONE_T)
    );

    always #18.518 CLK = ~CLK;

    // Receptor de prueba
    task recibir(output [7:0] dato);
        begin
            @(negedge TX);                            // bit de inicio
            repeat (CPB/2) @(posedge CLK);
            if (TX !== 1'b0) begin $display("ERROR: bit de inicio"); errores = errores + 1; end
            for (k = 0; k < 8; k = k + 1) begin
                repeat (CPB) @(posedge CLK);
                dato[k] = TX;
            end
            repeat (CPB) @(posedge CLK);
            if (TX !== 1'b1) begin $display("ERROR: bit de parada"); errores = errores + 1; end
        end
    endtask

    initial begin
        datos[0] = 8'hAA; datos[1] = 8'h55; datos[2] = 8'h3C;
        $dumpfile("uart_tx_TB.vcd");
        $dumpvars(0, uart_tx_TB);
        repeat (3) @(negedge CLK); RST = 0;
        repeat (5) @(negedge CLK);
        if (TX !== 1'b1 || BUSY !== 1'b0) begin $display("ERROR: reposo"); errores = errores + 1; end
        for (i = 0; i < 3; i = i + 1) begin
            fork
                recibir(rx_byte);                       // receptor listo antes de enviar
                begin
                    DATA_IN = datos[i]; INIT_T = 1;
                    @(negedge CLK); INIT_T = 0;
                    @(posedge DONE_T);
                end
            join
            if (rx_byte !== datos[i]) begin
                $display("ERROR: enviado %h recibido %h", datos[i], rx_byte);
                errores = errores + 1;
            end else
                $display("byte %0d: enviado %h recibido %h", i, datos[i], rx_byte);
            repeat (20) @(negedge CLK);
        end
        if (errores == 0) $display("uart_tx_TB: OK");
        else              $display("uart_tx_TB: %0d errores", errores);
        $finish;
    end
endmodule
