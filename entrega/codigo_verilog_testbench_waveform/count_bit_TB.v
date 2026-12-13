`timescale 1ns/1ps
// Testbench de count_bit: cuenta de 0 a 7, desbordamiento y reinicio.
module count_bit_TB;
    reg        CLK = 0, RST_B = 1, INC_B = 0;
    wire [2:0] bit_idx;
    integer    i, errores = 0;

    count_bit dut (.CLK(CLK), .RST_B(RST_B), .INC_B(INC_B), .bit_idx(bit_idx));

    always #18.518 CLK = ~CLK;

    initial begin
        $dumpfile("count_bit_TB.vcd");
        $dumpvars(0, count_bit_TB);
        @(negedge CLK);
        RST_B = 0;
        for (i = 0; i < 8; i = i + 1) begin
            if (bit_idx !== i) begin
                $display("ERROR: bit_idx=%0d esperado=%0d", bit_idx, i);
                errores = errores + 1;
            end
            INC_B = 1; @(negedge CLK);
            INC_B = 0; @(negedge CLK);
        end
        if (bit_idx !== 0) begin       // 7 + 1 vuelve a 0
            $display("ERROR: no volvio a 0"); errores = errores + 1;
        end
        INC_B = 1; repeat (3) @(negedge CLK);
        INC_B = 0; RST_B = 1; @(negedge CLK);
        if (bit_idx !== 0) begin
            $display("ERROR: RST_B no reinicia"); errores = errores + 1;
        end
        RST_B = 0; @(negedge CLK);
        if (errores == 0) $display("count_bit_TB: OK");
        else              $display("count_bit_TB: %0d errores", errores);
        $finish;
    end
endmodule
