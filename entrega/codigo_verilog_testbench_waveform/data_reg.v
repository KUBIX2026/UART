// data_reg: registro del byte a transmitir.
//   LOAD = 1 -> data_reg = DATA_IN
module data_reg (
    input            CLK,
    input            RST,
    input            LOAD,
    input      [7:0] DATA_IN,
    output reg [7:0] data_reg
);
    always @(posedge CLK) begin
        if (RST)
            data_reg <= 8'd0;
        else if (LOAD)
            data_reg <= DATA_IN;
    end
endmodule
