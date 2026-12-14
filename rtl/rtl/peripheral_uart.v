// peripheral_uart.v
// Periferico UART mapeado en memoria (MMIO) para el SoC FemtoRV32.
// Rango del periferico: 0x00400000 - 0x0040FFFF (el decodificador de
// direcciones del SoC activa cs cuando la direccion cae en ese rango).
//
// Mapa de registros (addr = desplazamiento dentro del periferico):
//   0x00  DATA   (escritura) byte a enviar en d_in[7:0]; inicia el envio.
//   0x04  STATUS (lectura)   bit 0 = busy (1 = el transmisor esta ocupado).
//
// Uso desde C:
//   #define UART_DATA   (*(volatile unsigned int*)0x00400000)
//   #define UART_STATUS (*(volatile unsigned int*)0x00400004)
//   while (UART_STATUS & 1);   // esperar a que termine el byte anterior
//   UART_DATA = byte;          // enviar

module peripheral_uart #(
    parameter CLK_FREQ = 27_000_000,
    parameter BAUD     = 115_200
)(
    input  wire        clk,
    input  wire        rst,
    input  wire        cs,          // chip select (desde el decodificador)
    input  wire        rd,          // lectura del procesador
    input  wire        wr,          // escritura del procesador
    input  wire [4:0]  addr,        // bits bajos de la direccion
    input  wire [31:0] d_in,        // dato que escribe el procesador
    output reg  [31:0] d_out,       // dato que lee el procesador
    output wire        uart_tx      // pin TX hacia la pantalla M5Stack
);
    localparam ADDR_DATA   = 5'h00;
    localparam ADDR_STATUS = 5'h04;

    reg        start   = 1'b0;
    reg  [7:0] tx_byte = 8'h00;
    wire       busy;

    uart_tx #(.CLK_FREQ(CLK_FREQ), .BAUD(BAUD)) tx0 (
        .clk     (clk),
        .rst     (rst),
        .start   (start),
        .data_in (tx_byte),
        .tx      (uart_tx),
        .busy    (busy),
        .done    ()
    );

    // Escritura: guardar el byte y dar un pulso de start de 1 ciclo.
    // Si el transmisor esta ocupado, el byte se ignora (el programa
    // debe revisar STATUS antes de escribir).
    always @(posedge clk) begin
        if (rst) begin
            start   <= 1'b0;
            tx_byte <= 8'h00;
        end else begin
            start <= 1'b0;
            if (cs && wr && addr == ADDR_DATA && !busy && !start) begin
                tx_byte <= d_in[7:0];
                start   <= 1'b1;
            end
        end
    end

    // Lectura: STATUS devuelve busy en el bit 0.
    // (start tambien cuenta como ocupado, para cubrir el ciclo en que
    //  el byte ya se acepto pero el transmisor aun no ha arrancado).
    always @(*) begin
        d_out = 32'h0;
        if (cs && rd && addr == ADDR_STATUS)
            d_out = {31'b0, busy | start};
    end
endmodule
