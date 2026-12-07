`timescale 1ns/1ps

module tb;
    reg clk = 0;
    reg rst = 1;
    reg ram_write_seen = 0;
    reg ram_read_seen = 0;
    integer row;
    integer col;
    integer k;
    integer expected;
    integer matrix_b [0:15];

    top dut(.clk(clk), .rst(rst));
    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (!rst) begin
            if (dut.mem_bvalid && dut.mem_bready && dut.mem_bresp == 2'b00)
                ram_write_seen <= 1;
            if (dut.mem_rvalid && dut.mem_rready && dut.mem_rresp == 2'b00)
                ram_read_seen <= 1;
        end
    end

    initial begin
        if ($test$plusargs("vcd")) begin
            $dumpfile("processor_system.vcd");
            $dumpvars(0, tb);
        end

        repeat (3) @(negedge clk);
        rst = 0;
        wait (dut.processor_inst.reg_file_inst.registers[31] === 32'd1);
        @(negedge clk);

        // The program loads A with 1..16 and multiplies it by this B.
        matrix_b[0] = 1;  matrix_b[1] = 2;  matrix_b[2] = 3;  matrix_b[3] = 4;
        matrix_b[4] = 4;  matrix_b[5] = 3;  matrix_b[6] = 2;  matrix_b[7] = 1;
        matrix_b[8] = 2;  matrix_b[9] = 1;  matrix_b[10] = 4; matrix_b[11] = 3;
        matrix_b[12] = 3; matrix_b[13] = 4; matrix_b[14] = 1; matrix_b[15] = 2;
        for (row = 0; row < 4; row = row + 1) begin
            for (col = 0; col < 4; col = col + 1) begin
                expected = 0;
                for (k = 0; k < 4; k = k + 1)
                    expected = expected + (4*row + k + 1) * matrix_b[4*k + col];
                if (dut.processor_inst.reg_file_inst.registers[12 + 4*row + col] !== expected)
                    $fatal(1, "C[%0d,%0d]: expected %0d, got %h", row, col, expected,
                           dut.processor_inst.reg_file_inst.registers[12 + 4*row + col]);
            end
        end

        if (!ram_write_seen || !ram_read_seen)
            $fatal(1, "Missing RAM write or read response");
        if (dut.processor_inst.reg_file_inst.registers[11] !== 32'h5a6)
            $fatal(1, "RAM round trip: expected 0x5a6, got %h",
                   dut.processor_inst.reg_file_inst.registers[11]);

        $display("PASS: CPU read all 16 systolic results and completed the RAM round trip");
        $finish;
    end

    initial begin
        #20000;
        $fatal(1, "CPU integration test timed out");
    end
endmodule
