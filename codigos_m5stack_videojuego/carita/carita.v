module uart_tx (
    input clk, input start, input [7:0] data,
    output reg tx = 1, output busy
);
    localparam DIV = 234;          // 27 MHz / 115200
    reg [8:0] cnt = 0;
    reg [3:0] bitn = 0;
    reg [9:0] sh = 0;
    reg active = 0;
    assign busy = active;

    always @(posedge clk) begin
        if (!active) begin
            if (start) begin
                sh <= {1'b1, data, 1'b0};
                active <= 1; cnt <= 0; bitn <= 0; tx <= 0;
            end
        end else if (cnt == DIV-1) begin
            cnt <= 0;
            if (bitn == 9) begin active <= 0; tx <= 1; end
            else begin bitn <= bitn + 1; tx <= sh[bitn+1]; end
        end else cnt <= cnt + 1;
    end
endmodule

module top (
    input clk,
    input key_n,                 // "la serpiente comio" (boton, activo en 0)
    output uart_tx_pin
);
    reg [10:0] rom [0:511];
    initial $readmemh("frames.hex", rom);

    localparam S_IDLE = 0, S_FETCH = 1, S_LATCH = 2, S_BUSY = 3,
               S_GAP = 4, S_PAUSE = 5;
    reg [2:0]  st = S_IDLE;
    reg [8:0]  addr = 0;
    reg [10:0] word = 0;
    reg [23:0] cnt = 0;
    reg        first = 1;        // se muestra una vez al cargar
    reg        start = 0;
    reg [7:0]  data_reg = 0;
    reg [1:0]  ksync = 2'b11;
    wire       press = (ksync == 2'b10);
    wire       busy;

    uart_tx u (.clk(clk), .start(start), .data(data_reg),
               .tx(uart_tx_pin), .busy(busy));

    always @(posedge clk) begin
        start <= 0;
        word  <= rom[addr];
        ksync <= {ksync[0], key_n};
        case (st)
            S_IDLE: begin
                cnt <= cnt + 1;
                if ((first && cnt == 24'hFFFFFF) || press) begin
                    first <= 0; cnt <= 0; addr <= 0; st <= S_FETCH;
                end
            end
            S_FETCH: st <= S_LATCH;
            S_LATCH: begin
                data_reg <= word[7:0];
                start <= 1;
                st <= S_BUSY;
            end
            S_BUSY: if (!busy && !start) begin
                if (word[10]) begin          // fin de la animacion
                    cnt <= 0; st <= S_IDLE;
                end else if (word[9]) begin  // fin de un paso: pausa
                    addr <= addr + 1; cnt <= 0; st <= S_PAUSE;
                end else if (word[8]) begin  // fin de una trama
                    addr <= addr + 1; cnt <= 0; st <= S_GAP;
                end else begin
                    addr <= addr + 1; st <= S_FETCH;
                end
            end
            S_GAP: begin                     // ~10 ms entre tramas
                cnt <= cnt + 1;
                if (cnt == 24'd270000) begin cnt <= 0; st <= S_FETCH; end
            end
            S_PAUSE: begin                   // ~0.3 s entre movimientos
                cnt <= cnt + 1;
                if (cnt == 24'h7FFFFF) begin cnt <= 0; st <= S_FETCH; end
            end
        endcase
    end
endmodule
