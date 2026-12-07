// `timescale 1ns/1ps
// // ============================================================
// // Testbench: systolic_controller row-write (SWRA/SWRB)
// // Covers:
// //   1. SWRA writes a full packed row into matrixA_sram, verified via bulk_data_out
// //   2. SWRB writes a full packed row into matrixB_sram, verified via bulk_data_out
// //   3. SWRA/SWRB immediately followed by SMAT (back-to-back) — timing risk case
// //   4. Regression: default $readmemh-loaded matrix still computes correctly
// //      when no SWRA/SWRB is issued at all
// // ============================================================

// module sa_rowwrite_tb;

//     reg clk;
//     reg rst;

//     reg         SystolicStart;
//     reg         SystolicRead;
//     reg         SystolicWriteA;
//     reg         SystolicWriteB;
//     reg  [31:0] write_data;
//     reg  [1:0]  write_row;
//     reg  [4:0]  result_index;

//     wire [31:0] read_data;
//     wire        busy;

//     integer i;
//     reg [31:0] expected;

//     // ------------------------------------------------
//     // DUT
//     // ------------------------------------------------
//     systolic_controller dut (
//         .clk            (clk),
//         .rst            (rst),
//         .SystolicStart  (SystolicStart),
//         .SystolicRead   (SystolicRead),
//         .SystolicWriteA (SystolicWriteA),
//         .SystolicWriteB (SystolicWriteB),
//         .write_data     (write_data),
//         .write_row      (write_row),
//         .result_index   (result_index),
//         .read_data      (read_data),
//         .busy           (busy)
//     );

//     // ------------------------------------------------
//     // Clock
//     // ------------------------------------------------
//     always #5 clk = ~clk;

//     // ------------------------------------------------
//     // Helper task: pulse SWRA for one row
//     // ------------------------------------------------
//     task write_row_a(input [1:0] row, input [31:0] packed_row);
//         begin
//             @(negedge clk);
//             SystolicWriteA = 1'b1;
//             write_row      = row;
//             write_data     = packed_row;
//             @(negedge clk);
//             SystolicWriteA = 1'b0;
//         end
//     endtask

//     task write_row_b(input [1:0] row, input [31:0] packed_row);
//         begin
//             @(negedge clk);
//             SystolicWriteB = 1'b1;
//             write_row      = row;
//             write_data     = packed_row;
//             @(negedge clk);
//             SystolicWriteB = 1'b0;
//         end
//     endtask

//     // Pulse SMAT (edge-detected start, so only needs to be high >=1 cycle)
//     task start_compute;
//         begin
//             @(negedge clk);
//             SystolicStart = 1'b1;
//             @(negedge clk);
//             SystolicStart = 1'b0;
//         end
//     endtask

//     // Wait until busy deasserts (compute + write_result done)
//     task wait_done;
//         begin
//             @(negedge clk);
//             while (busy) @(negedge clk);
//         end
//     endtask

//     initial begin
//         $dumpfile("sa_rowwrite_tb.vcd");
//         $dumpvars(0, sa_rowwrite_tb);

//         clk = 0;
//         rst = 1;
//         SystolicStart  = 0;
//         SystolicRead   = 0;
//         SystolicWriteA = 0;
//         SystolicWriteB = 0;
//         write_data     = 32'd0;
//         write_row      = 2'd0;
//         result_index   = 5'd0;

//         repeat (3) @(negedge clk);
//         rst = 0;
//         repeat (2) @(negedge clk);

//         // ==========================================================
//         // TEST 1: Regression — default .mem-loaded matrix still works
//         // (no SWRA/SWRB issued at all before SMAT)
//         // ==========================================================
//         $display("=== TEST 1: Regression, default .mem data, no row-write ===");
//         start_compute;
//         wait_done;
//         result_index = 5'd0;
//         @(negedge clk);
//         $display("  C11 (default data) = %0d (expect: value matching matrixA.mem/matrixB.mem defaults)", read_data);

//         repeat (3) @(negedge clk);

//         // ==========================================================
//         // TEST 2: SWRA row write, verify via a full recompute
//         // Row 0 of A = {col3=8'h04, col2=8'h03, col1=8'h02, col0=8'h01}
//         // packed as {col3,col2,col1,col0} -> 32'h04030201
//         // ==========================================================
//         $display("=== TEST 2: SWRA row write (row 0) ===");
//         write_row_a(2'd0, 32'h04030201);
//         write_row_a(2'd1, 32'h08070605);
//         write_row_a(2'd2, 32'h0C0B0A09);
//         write_row_a(2'd3, 32'h100F0E0D);

//         // ==========================================================
//         // TEST 3: SWRB row write
//         // Identity-like matrix B for easy manual-check: row0={1,0,0,0}, etc.
//         // packed as {col3,col2,col1,col0}
//         // ==========================================================
//         $display("=== TEST 3: SWRB row write (identity-style) ===");
//         write_row_b(2'd0, 32'h00000001); // col0=1, rest 0
//         write_row_b(2'd1, 32'h00000100); // col1=1
//         write_row_b(2'd2, 32'h00010000); // col2=1
//         write_row_b(2'd3, 32'h01000000); // col3=1

//         // ==========================================================
//         // TEST 4: Back-to-back SWRA -> SMAT (the timing risk case)
//         // Issue last row write, then immediately SMAT with no extra
//         // settle cycles, confirm LOAD_MATRIX sees the fresh data.
//         // ==========================================================
//         $display("=== TEST 4: Back-to-back SWRA row3 -> immediate SMAT ===");
//         write_row_a(2'd3, 32'h100F0E0D); // re-issue last row right before start
//         start_compute;                  // fired on the very next cycle after write
//         wait_done;

//         result_index = 5'd0;
//         @(negedge clk);
//         // With B as identity-style above, C11 should equal A_reg[0] (row0*col0 pattern)
//         // Exact expected value depends on your systolic array's C11 mapping —
//         // print and manually cross-check against a hand computation for A row0/col patterns.
//         $display("  C11 (after fresh SWRA/SWRB, back-to-back SMAT) = %0d", read_data);

//         result_index = 5'd5;
//         @(negedge clk);
//         $display("  Cxx at index 5 = %0d", read_data);

//         repeat (3) @(negedge clk);
//         $display("=== ALL TESTS ISSUED — cross-check printed values against hand-computed expectations ===");
//         $finish;
//     end

// endmodule
`timescale 1ns/1ps
// ============================================================
// Testbench: systolic_controller row-write (SWRA/SWRB)
// Covers:
//   1. SWRA writes a full packed row into matrixA_sram, verified via bulk_data_out
//   2. SWRB writes a full packed row into matrixB_sram, verified via bulk_data_out
//   3. SWRA/SWRB immediately followed by SMAT (back-to-back) — timing risk case
//   4. Regression: default $readmemh-loaded matrix still computes correctly
//      when no SWRA/SWRB is issued at all
// ============================================================
`timescale 1ns/1ps

module sa_rowwrite_tb;

    reg clk;
    reg rst;

    reg        SystolicStart;
    reg        SystolicRead;
    reg        SystolicWriteA;
    reg        SystolicWriteB;
    reg  [31:0] write_data;
    reg  [1:0]  write_row;
    reg  [4:0]  result_index;

    wire [31:0] read_data;
    wire        busy;

    integer i;
    reg [31:0] expected;

    // ------------------------------------------------
    // DUT
    // ------------------------------------------------
    systolic_controller dut (
        .clk            (clk),
        .rst            (rst),
        .SystolicStart  (SystolicStart),
        .SystolicRead   (SystolicRead),
        .SystolicWriteA (SystolicWriteA),
        .SystolicWriteB (SystolicWriteB),
        .write_data     (write_data),
        .write_row      (write_row),
        .result_index   (result_index),
        .read_data      (read_data),
        .busy           (busy)
    );

    // ------------------------------------------------
    // Clock
    // ------------------------------------------------
    always #5 clk = ~clk;

    // ------------------------------------------------
    // Helper task: pulse SWRA for one row
    // ------------------------------------------------
    task write_row_a(input [1:0] row, input [31:0] packed_row);
        begin
            @(negedge clk);
            SystolicWriteA = 1'b1;
            write_row      = row;
            write_data     = packed_row;
            @(negedge clk);
            SystolicWriteA = 1'b0;
        end
    endtask

    task write_row_b(input [1:0] row, input [31:0] packed_row);
        begin
            @(negedge clk);
            SystolicWriteB = 1'b1;
            write_row      = row;
            write_data     = packed_row;
            @(negedge clk);
            SystolicWriteB = 1'b0;
        end
    endtask

    // Pulse SMAT (edge-detected start, so only needs to be high >=1 cycle)
    task start_compute;
        begin
            @(negedge clk);
            SystolicStart = 1'b1;
            @(negedge clk);
            SystolicStart = 1'b0;
        end
    endtask

    // Wait until busy deasserts (compute + write_result done)
    task wait_done;
        begin
            @(negedge clk);
            while (busy) @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("sa_rowwrite_tb.vcd");
        $dumpvars(0, sa_rowwrite_tb);

        clk = 0;
        rst = 1;
        SystolicStart  = 0;
        SystolicRead   = 0;
        SystolicWriteA = 0;
        SystolicWriteB = 0;
        write_data     = 32'd0;
        write_row      = 2'd0;
        result_index   = 5'd0;

        repeat (3) @(negedge clk);
        rst = 0;
        repeat (2) @(negedge clk);

        // ==========================================================
        // TEST 1: Regression — default .mem-loaded matrix still works
        // (no SWRA/SWRB issued at all before SMAT)
        // ==========================================================
        $display("=== TEST 1: Regression, default .mem data, no row-write ===");
        start_compute;
        wait_done;
        result_index = 5'd0;
        @(negedge clk);
        $display("  C11 (default data) = %0d (expect: value matching matrixA.mem/matrixB.mem defaults)", read_data);

        repeat (3) @(negedge clk);

        // ==========================================================
        // TEST 2: SWRA row write, verify via a full recompute
        // Row 0 of A = {col3=8'h04, col2=8'h03, col1=8'h02, col0=8'h01}
        // packed as {col3,col2,col1,col0} -> 32'h04030201
        // ==========================================================
        $display("=== TEST 2: SWRA row write (row 0) ===");
        write_row_a(2'd0, 32'h04030201);
        $display("  after row0 write: matA_bulk_in = %h  (expect ...04030201 in low 32 bits)", dut.matA_bulk_in);
        write_row_a(2'd1, 32'h08070605);
        $display("  after row1 write: matA_bulk_in = %h  (expect ...0807060504030201)", dut.matA_bulk_in);
        write_row_a(2'd2, 32'h0C0B0A09);
        write_row_a(2'd3, 32'h100F0E0D);
        $display("  after all 4 rows: matA_bulk_in = %h", dut.matA_bulk_in);
        $display("  (expect: 100f0e0d0c0b0a090807060504030201)");

        // ==========================================================
        // TEST 3: SWRB row write
        // Identity-like matrix B for easy manual-check: row0={1,0,0,0}, etc.
        // packed as {col3,col2,col1,col0}
        // ==========================================================
        $display("=== TEST 3: SWRB row write (identity-style) ===");
        write_row_b(2'd0, 32'h00000001); // col0=1, rest 0
        write_row_b(2'd1, 32'h00000100); // col1=1
        write_row_b(2'd2, 32'h00010000); // col2=1
        write_row_b(2'd3, 32'h01000000); // col3=1
        $display("  after all 4 rows: matB_bulk_in = %h", dut.matB_bulk_in);
        $display("  (expect identity pattern: 01000000000100000000010000000001)");

        // ==========================================================
        // TEST 4: Back-to-back SWRA -> SMAT (the timing risk case)
        // Issue last row write, then immediately SMAT with no extra
        // settle cycles, confirm LOAD_MATRIX sees the fresh data.
        // ==========================================================
        $display("=== TEST 4: Back-to-back SWRA row3 -> immediate SMAT ===");
        write_row_a(2'd3, 32'h100F0E0D); // re-issue last row right before start
        start_compute;                  // fired on the very next cycle after write
        wait_done;

        result_index = 5'd0;
        @(negedge clk);
        $display("  C11 (after fresh SWRA/SWRB, back-to-back SMAT) = %0d", read_data);

        result_index = 5'd5;
        @(negedge clk);
        $display("  Cxx at index 5 = %0d", read_data);

        repeat (3) @(negedge clk);

        // ==========================================================
        // TEST 5: Run SMAT twice in a row with IDENTICAL operands,
        // confirm both results match — regression guard against
        // partial_sum carrying over between separate SMAT operations
        // ==========================================================
        $display("=== TEST 5: repeated SMAT, checking for accumulator carryover ===");
        start_compute;
        wait_done;
        result_index = 5'd0;
        @(negedge clk);
        expected = read_data;
        $display("  First SMAT, C11 = %0d", expected);

        start_compute;   // same A/B still resident, no new writes
        wait_done;
        result_index = 5'd0;
        @(negedge clk);
        $display("  Second SMAT (same operands), C11 = %0d (must equal %0d)", read_data, expected);
        if (read_data !== expected)
            $fatal(1, "Accumulator carryover detected");
        else
            $display("  PASS: no carryover");

        repeat (3) @(negedge clk);
        $display("=== ALL TESTS ISSUED — cross-check printed values against hand-computed expectations ===");
        $finish;
    end

endmodule