// ctrl_tx: unidad de control (maquina de estados) del transmisor UART.
//
// Estados:
//   IDLE  : linea en reposo (TX = 1). Espera INIT_T.
//   START : envia el bit de inicio (TX = 0) durante CPB ciclos.
//   DATA  : envia data_reg[bit_idx] durante CPB ciclos por bit, bit 0 a 7.
//   STOP  : envia el bit de parada (TX = 1) durante CPB ciclos.
//   DONE  : DONE_T = 1 durante un ciclo y vuelve a IDLE.
//
// Entradas de estado: Z (fin de bit), B (ultimo bit de datos).
module ctrl_tx (
    input            CLK,
    input            RST,
    input            INIT_T,
    input            Z,
    input            B,
    output reg       RST_C,
    output reg       INC_C,
    output reg       RST_B,
    output reg       INC_B,
    output reg       LOAD,
    output reg [1:0] SEL_TX,
    output reg       BUSY,
    output reg       DONE_T
);
    localparam IDLE  = 3'd0,
               START = 3'd1,
               DATA  = 3'd2,
               STOP  = 3'd3,
               DONE  = 3'd4;

    reg [2:0] state, next_state;

    // Registro de estado
    always @(posedge CLK) begin
        if (RST)
            state <= IDLE;
        else
            state <= next_state;
    end

    // Transiciones
    always @(*) begin
        next_state = state;
        case (state)
            IDLE:  if (INIT_T) next_state = START;
            START: if (Z)      next_state = DATA;
            DATA:  if (Z && B) next_state = STOP;
            STOP:  if (Z)      next_state = DONE;
            DONE:              next_state = IDLE;
            default:           next_state = IDLE;
        endcase
    end

    // Salidas
    always @(*) begin
        RST_C  = 1'b0;
        INC_C  = 1'b0;
        RST_B  = 1'b0;
        INC_B  = 1'b0;
        LOAD   = 1'b0;
        SEL_TX = 2'd0;
        BUSY   = 1'b1;
        DONE_T = 1'b0;
        case (state)
            IDLE: begin
                BUSY  = 1'b0;
                RST_C = 1'b1;
                RST_B = 1'b1;
                LOAD  = INIT_T;
            end
            START: begin
                SEL_TX = 2'd1;
                INC_C  = 1'b1;
                RST_C  = Z;
            end
            DATA: begin
                SEL_TX = 2'd2;
                INC_C  = 1'b1;
                RST_C  = Z;
                INC_B  = Z & ~B;
            end
            STOP: begin
                SEL_TX = 2'd0;
                INC_C  = 1'b1;
                RST_C  = Z;
            end
            DONE: begin
                SEL_TX = 2'd0;
                DONE_T = 1'b1;
            end
            default: ;
        endcase
    end
endmodule
