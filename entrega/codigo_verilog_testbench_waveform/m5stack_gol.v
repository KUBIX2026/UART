// m5stack_gol: modulo superior.
// Lee las tramas de la pantalla M5Stack Chain RGB guardadas en la ROM
// (frames.hex, generado con gen.py) y las envia byte a byte con uart_tx.
// Muestra la animacion "gol" una vez al iniciar y cada vez que se presiona KEY_N.
//
// Cada palabra de la ROM tiene 11 bits:
//   word[7:0] = byte a enviar
//   word[8]   = fin de trama      -> espera T_GAP ciclos
//   word[9]   = fin de un paso    -> espera T_PAUSA ciclos
//   word[10]  = fin de animacion  -> vuelve a S_IDLE
module m5stack_gol #(
    parameter CPB      = 234,        // 27 MHz / 115200
    parameter T_INICIO = 24'hFFFFFF, // ~0.6 s antes de la primera animacion
    parameter T_GAP    = 24'd270000, // ~10 ms entre tramas
    parameter T_PAUSA  = 24'h7FFFFF  // ~0.3 s entre pasos
) (
    input  CLK,
    input  RST,
    input  KEY_N,    // boton "gol", activo en 0
    output TX
);
    localparam S_IDLE  = 3'd0,
               S_FETCH = 3'd1,
               S_LATCH = 3'd2,
               S_BUSY  = 3'd3,
               S_GAP   = 3'd4,
               S_PAUSE = 3'd5;

    // ROM de tramas
    reg [10:0] rom [0:511];
    initial $readmemh("frames.hex", rom);

    reg [2:0]  state;
    reg [8:0]  addr;
    reg [10:0] word;
    reg [23:0] cnt;
    reg        first;
    reg        INIT_T;
    reg  [7:0] DATA_IN;
    reg  [1:0] key_sync;
    wire       press = (key_sync == 2'b10);   // flanco de bajada del boton
    wire       BUSY, DONE_T;

    uart_tx #(.CPB(CPB)) tx0 (
        .CLK(CLK), .RST(RST), .INIT_T(INIT_T), .DATA_IN(DATA_IN),
        .TX(TX), .BUSY(BUSY), .DONE_T(DONE_T)
    );

    // Lectura de la ROM
    always @(posedge CLK)
        word <= rom[addr];

    // Unidad de control
    always @(posedge CLK) begin
        if (RST) begin
            state    <= S_IDLE;
            addr     <= 9'd0;
            cnt      <= 24'd0;
            first    <= 1'b1;
            INIT_T   <= 1'b0;
            DATA_IN  <= 8'd0;
            key_sync <= 2'b11;
        end else begin
            INIT_T   <= 1'b0;
            key_sync <= {key_sync[0], KEY_N};
            case (state)
                S_IDLE: begin
                    cnt <= cnt + 1'b1;
                    if ((first && cnt == T_INICIO) || press) begin
                        first <= 1'b0;
                        cnt   <= 24'd0;
                        addr  <= 9'd0;
                        state <= S_FETCH;
                    end
                end
                S_FETCH: state <= S_LATCH;        // espera la lectura de la ROM
                S_LATCH: begin
                    DATA_IN <= word[7:0];
                    INIT_T  <= 1'b1;
                    state   <= S_BUSY;
                end
                S_BUSY: if (DONE_T) begin
                    if (word[10]) begin           // fin de la animacion
                        cnt   <= 24'd0;
                        state <= S_IDLE;
                    end else if (word[9]) begin   // fin de un paso
                        addr  <= addr + 1'b1;
                        cnt   <= 24'd0;
                        state <= S_PAUSE;
                    end else if (word[8]) begin   // fin de una trama
                        addr  <= addr + 1'b1;
                        cnt   <= 24'd0;
                        state <= S_GAP;
                    end else begin                // siguiente byte
                        addr  <= addr + 1'b1;
                        state <= S_FETCH;
                    end
                end
                S_GAP: begin
                    cnt <= cnt + 1'b1;
                    if (cnt == T_GAP) begin cnt <= 24'd0; state <= S_FETCH; end
                end
                S_PAUSE: begin
                    cnt <= cnt + 1'b1;
                    if (cnt == T_PAUSA) begin cnt <= 24'd0; state <= S_FETCH; end
                end
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule
