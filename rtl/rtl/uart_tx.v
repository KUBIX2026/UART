// uart_tx.v
// Transmisor UART 8N1: 1 bit de inicio (0), 8 bits de datos (LSB primero),
// 1 bit de parada (1). Sin paridad.
//
// Uso: poner el byte en data_in y dar un pulso de 1 ciclo en start.
//      busy = 1 mientras se envia el byte.
//      done = pulso de 1 ciclo al terminar el bit de parada.

module uart_tx #(
    parameter CLK_FREQ = 27_000_000,   // reloj de la FPGA (Hz)
    parameter BAUD     = 115_200       // velocidad UART (baudios)
)(
    input  wire       clk,
    input  wire       rst,             // reset activo en 1
    input  wire       start,           // pulso: empezar a enviar
    input  wire [7:0] data_in,         // byte a enviar
    output reg        tx,              // linea serial
    output wire       busy,            // 1 = enviando
    output reg        done             // pulso: byte enviado
);
    localparam CPB = CLK_FREQ / BAUD;  // ciclos por bit (27 MHz / 115200 = 234)

    // Estados
    localparam IDLE  = 2'd0,
               START = 2'd1,
               DATA  = 2'd2,
               STOP  = 2'd3;

    reg [1:0]  state    = IDLE;
    reg [15:0] count    = 0;           // contador de baudios
    reg [2:0]  bit_idx  = 0;           // contador de bits (0..7)
    reg [7:0]  data_reg = 0;           // copia del byte

    assign busy = (state != IDLE);

    always @(posedge clk) begin
        if (rst) begin
            state   <= IDLE;
            tx      <= 1'b1;
            count   <= 0;
            bit_idx <= 0;
            done    <= 1'b0;
        end else begin
            done <= 1'b0;

            case (state)
                IDLE: begin
                    tx <= 1'b1;                    // reposo en 1
                    if (start) begin
                        data_reg <= data_in;
                        count    <= 0;
                        state    <= START;
                    end
                end

                START: begin
                    tx <= 1'b0;                    // bit de inicio
                    if (count == CPB-1) begin
                        count   <= 0;
                        bit_idx <= 0;
                        state   <= DATA;
                    end else count <= count + 1;
                end

                DATA: begin
                    tx <= data_reg[bit_idx];       // bit de datos
                    if (count == CPB-1) begin
                        count <= 0;
                        if (bit_idx == 3'd7) state <= STOP;
                        else bit_idx <= bit_idx + 1;
                    end else count <= count + 1;
                end

                STOP: begin
                    tx <= 1'b1;                    // bit de parada
                    if (count == CPB-1) begin
                        count <= 0;
                        done  <= 1'b1;
                        state <= IDLE;
                    end else count <= count + 1;
                end
            endcase
        end
    end
endmodule
