// `timescale 1ns/1ps

// module systolic_axi_slave(
//     input wire clk,
//     input wire rst,

//     // ============================================
//     // AXI READ
//     // ============================================
//     input wire [31:0] syst_read_addr,
//     input wire syst_read_addr_valid,
//     output wire syst_read_addr_ready,

//     output reg [31:0] syst_read_data,
//     output wire [1:0] syst_read_resp,
//     output reg syst_read_data_valid,
//     input wire syst_read_data_ready,

//     // ============================================
//     // AXI WRITE
//     // ============================================
//     input wire [31:0] syst_write_addr,
//     input wire syst_write_addr_valid,
//     output wire syst_write_addr_ready,

//     input wire [31:0] syst_write_data,
//     input wire [3:0] syst_write_strb,
//     input wire syst_write_data_valid,
//     output wire syst_write_data_ready,

//     output wire [1:0] syst_write_resp,
//     output reg syst_write_resp_valid,
//     input wire syst_write_resp_ready
// );

//     // ============================================
//     // ADDRESS MAP
//     // ============================================
//     localparam A_BASE      = 32'h8000_0000;
//     localparam B_BASE      = 32'h8000_0100;
//     localparam CTRL_ADDR   = 32'h8000_0200;
//     localparam RESULT_BASE = 32'h8000_0300;

//     localparam A_END      = 32'h8000_0010;
//     localparam B_END      = 32'h8000_0110;
//     localparam RESULT_END = 32'h8000_0340;

//     // ============================================
//     // WRITE CAPTURE
//     // ============================================
//     reg aw_pending;
//     reg w_pending;

//     reg [31:0] awaddr_reg;
//     reg [31:0] wdata_reg;
//     reg [3:0]  wstrb_reg;

//     wire aw_fire;
//     wire w_fire;

//     assign syst_write_addr_ready =
//         !aw_pending && !syst_write_resp_valid;

//     assign syst_write_data_ready =
//         !w_pending && !syst_write_resp_valid;

//     assign aw_fire =
//         syst_write_addr_valid && syst_write_addr_ready;

//     assign w_fire =
//         syst_write_data_valid && syst_write_data_ready;

//     // ============================================
//     // SYSTOLIC CONTROL SIGNALS
//     // ============================================
//     reg        SystolicStart;
//     reg        SystolicRead;
//     reg        SystolicWriteA;
//     reg        SystolicWriteB;

//     reg [31:0] write_data;
//     reg [1:0]  write_row;
//     reg [4:0]  result_index;

//     wire        systolic_busy;
//     wire [31:0] systolic_read_data;

//     // ============================================
//     // EXISTING SYSTOLIC CONTROLLER
//     // ============================================
//     systolic_controller systolic_inst(
//         .clk(clk),
//         .rst(rst),

//         .SystolicStart(SystolicStart),
//         .SystolicRead(SystolicRead),

//         .SystolicWriteA(SystolicWriteA),
//         .SystolicWriteB(SystolicWriteB),

//         .write_data(write_data),
//         .write_row(write_row),

//         .result_index(result_index),

//         .busy(systolic_busy),
//         .read_data(systolic_read_data)
//     );

//     // ============================================
//     // WRITE RESPONSE
//     // ============================================
//     assign syst_write_resp = 2'b00;

//     // ============================================
//     // WRITE HANDLING
//     // ============================================
//     always @(posedge clk or posedge rst) begin
//         if(rst) begin
//             aw_pending <= 1'b0;
//             w_pending <= 1'b0;

//             awaddr_reg <= 32'b0;
//             wdata_reg <= 32'b0;
//             wstrb_reg <= 4'b0;

//             syst_write_resp_valid <= 1'b0;

//             SystolicStart <= 1'b0;
//             SystolicRead <= 1'b0;
//             SystolicWriteA <= 1'b0;
//             SystolicWriteB <= 1'b0;

//             write_data <= 32'b0;
//             write_row <= 2'b0;
//         end
//         else begin

//             // Default: all systolic command pulses are one cycle.
//             SystolicStart  <= 1'b0;
//             SystolicRead   <= 1'b0;
//             SystolicWriteA <= 1'b0;
//             SystolicWriteB <= 1'b0;

//             // Capture AW channel.
//             if(aw_fire) begin
//                 awaddr_reg <= syst_write_addr;
//                 aw_pending <= 1'b1;
//             end

//             // Capture W channel.
//             if(w_fire) begin
//                 wdata_reg <= syst_write_data;
//                 wstrb_reg <= syst_write_strb;
//                 w_pending <= 1'b1;
//             end

//             // Execute when both parts are available.
//             if((aw_pending || aw_fire) &&
//                (w_pending || w_fire) &&
//                !syst_write_resp_valid) begin

//                 // Select current-cycle values if they arrived now.
//                 if(aw_fire)
//                     awaddr_reg <= syst_write_addr;

//                 if(w_fire) begin
//                     wdata_reg <= syst_write_data;
//                     wstrb_reg <= syst_write_strb;
//                 end

//                 // ------------------------------------
//                 // Matrix A
//                 // ------------------------------------
//                 if((aw_fire ? syst_write_addr : awaddr_reg) >= A_BASE &&
//                    (aw_fire ? syst_write_addr : awaddr_reg) < A_END) begin

//                     SystolicWriteA <= 1'b1;

//                     write_data <=
//                         w_fire ? syst_write_data : wdata_reg;

//                     write_row <=
//                         (aw_fire ? syst_write_addr : awaddr_reg)[3:2];
//                 end

//                 // ------------------------------------
//                 // Matrix B
//                 // ------------------------------------
//                 else if((aw_fire ? syst_write_addr : awaddr_reg) >= B_BASE &&
//                         (aw_fire ? syst_write_addr : awaddr_reg) < B_END) begin

//                     SystolicWriteB <= 1'b1;

//                     write_data <=
//                         w_fire ? syst_write_data : wdata_reg;

//                     write_row <=
//                         (aw_fire ? syst_write_addr : awaddr_reg)[3:2];
//                 end

//                 // ------------------------------------
//                 // Start
//                 // ------------------------------------
//                 else if((aw_fire ? syst_write_addr : awaddr_reg) == CTRL_ADDR) begin
//                     SystolicStart <= 1'b1;
//                 end

//                 aw_pending <= 1'b0;
//                 w_pending <= 1'b0;

//                 syst_write_resp_valid <= 1'b1;
//             end

//             // Complete B response handshake.
//             if(syst_write_resp_valid && syst_write_resp_ready)
//                 syst_write_resp_valid <= 1'b0;
//         end
//     end

//     // ============================================
//     // READ SIDE
//     // ============================================
//     reg read_pending;
//     reg [4:0] read_index_reg;

//     wire read_fire;

//     assign syst_read_addr_ready =
//         !read_pending && !syst_read_data_valid;

//     assign read_fire =
//         syst_read_addr_valid && syst_read_addr_ready;

//     assign syst_read_resp = 2'b00;

//     always @(posedge clk or posedge rst) begin
//         if(rst) begin
//             read_pending <= 1'b0;
//             read_index_reg <= 5'd0;
//             syst_read_data <= 32'b0;
//             syst_read_data_valid <= 1'b0;
//             result_index <= 5'd0;
//             SystolicRead <= 1'b0;
//         end
//         else begin

//             SystolicRead <= 1'b0;

//             // Capture read request.
//             if(read_fire) begin
//                 if((syst_read_addr >= RESULT_BASE) &&
//                    (syst_read_addr < RESULT_END)) begin

//                     read_index_reg <=
//                         (syst_read_addr - RESULT_BASE) >> 2;

//                     result_index <=
//                         (syst_read_addr - RESULT_BASE) >> 2;

//                     read_pending <= 1'b1;
//                     SystolicRead <= 1'b1;
//                 end
//                 else begin
//                     read_pending <= 1'b1;
//                     read_index_reg <= 5'd0;
//                     result_index <= 5'd0;
//                 end
//             end

//             // One cycle after result_index changes,
//             // result SRAM data is available.
//             if(read_pending && !syst_read_data_valid) begin

//                 if(read_index_reg < 5'd16)
//                     syst_read_data <= systolic_read_data;
//                 else
//                     syst_read_data <= 32'hDEADBEEF;

//                 syst_read_data_valid <= 1'b1;
//                 read_pending <= 1'b0;
//             end

//             // Complete read response.
//             if(syst_read_data_valid && syst_read_data_ready)
//                 syst_read_data_valid <= 1'b0;
//         end
//     end

// endmodule

module systolic_axi_slave(
    input wire clk,
    input wire rst,

    // ============================================
    // AXI READ
    // ============================================
    input wire [31:0] syst_read_addr,
    input wire syst_read_addr_valid,
    output wire syst_read_addr_ready,

    output reg [31:0] syst_read_data,
    output wire [1:0] syst_read_resp,
    output reg syst_read_data_valid,
    input wire syst_read_data_ready,

    // ============================================
    // AXI WRITE
    // ============================================
    input wire [31:0] syst_write_addr,
    input wire syst_write_addr_valid,
    output wire syst_write_addr_ready,

    input wire [31:0] syst_write_data,
    input wire [3:0] syst_write_strb,
    input wire syst_write_data_valid,
    output wire syst_write_data_ready,

    output wire [1:0] syst_write_resp,
    output reg syst_write_resp_valid,
    input wire syst_write_resp_ready,

    // Vivado observation taps.  These are copies of existing internal
    // signals and are not consumed by the functional logic.
    output wire        debug_systolic_start,
    output wire        debug_systolic_busy,
    output wire [31:0] debug_systolic_result_data
);

    // ============================================
    // ADDRESS MAP
    // ============================================
    localparam A_BASE      = 32'h8000_0000;
    localparam B_BASE      = 32'h8000_0100;
    localparam CTRL_ADDR   = 32'h8000_0200;
    localparam RESULT_BASE = 32'h8000_0300;

    localparam A_END      = 32'h8000_0010;
    localparam B_END      = 32'h8000_0110;
    localparam RESULT_END = 32'h8000_0340;

    // ============================================
    // WRITE CAPTURE
    // ============================================
    reg aw_pending;
    reg w_pending;

    reg [31:0] awaddr_reg;
    reg [31:0] wdata_reg;
    reg [3:0]  wstrb_reg;

    wire aw_fire;
    wire w_fire;

    assign syst_write_addr_ready =
        !aw_pending && !syst_write_resp_valid;

    assign syst_write_data_ready =
        !w_pending && !syst_write_resp_valid;

    assign aw_fire =
        syst_write_addr_valid && syst_write_addr_ready;

    assign w_fire =
        syst_write_data_valid && syst_write_data_ready;

    // ============================================
    // SYSTOLIC CONTROL SIGNALS
    // ============================================
    reg        SystolicStart;
    reg        SystolicRead;
    reg        SystolicWriteA;
    reg        SystolicWriteB;

    reg [31:0] write_data;
    reg [1:0]  write_row;
    reg [4:0]  result_index;

    wire        systolic_busy;
    wire [31:0] systolic_read_data;

    // ============================================================
    // VIVADO FIX - 2026-08-15
    // OLD IMPLEMENTATION ABOVE KEPT FOR HISTORY
    // ============================================================
    assign debug_systolic_start       = SystolicStart;
    assign debug_systolic_busy        = systolic_busy;
    assign debug_systolic_result_data = systolic_read_data;

    // ============================================
    // EXISTING SYSTOLIC CONTROLLER
    // ============================================
    systolic_controller systolic_inst(
        .clk(clk),
        .rst(rst),

        .SystolicStart(SystolicStart),
        .SystolicRead(SystolicRead),

        .SystolicWriteA(SystolicWriteA),
        .SystolicWriteB(SystolicWriteB),

        .write_data(write_data),
        .write_row(write_row),

        .result_index(result_index),

        .busy(systolic_busy),
        .read_data(systolic_read_data)
    );

    // ============================================
    // WRITE RESPONSE
    // ============================================
    assign syst_write_resp = 2'b00;

    // ============================================
    // EFFECTIVE WRITE WIRES (Icarus Fix)
    // ============================================
    wire [31:0] effective_awaddr =
        aw_fire ? syst_write_addr : awaddr_reg;

    wire [31:0] effective_wdata =
        w_fire ? syst_write_data : wdata_reg;

    // ============================================
    // WRITE HANDLING
    // ============================================
    always @(posedge clk or posedge rst) begin
        if(rst) begin
            aw_pending <= 1'b0;
            w_pending <= 1'b0;

            awaddr_reg <= 32'b0;
            wdata_reg <= 32'b0;
            wstrb_reg <= 4'b0;

            syst_write_resp_valid <= 1'b0;

            SystolicStart <= 1'b0;
            SystolicRead <= 1'b0;
            SystolicWriteA <= 1'b0;
            SystolicWriteB <= 1'b0;

            write_data <= 32'b0;
            write_row <= 2'b0;
        end
        else begin

            // Default: all systolic command pulses are one cycle.
            SystolicStart  <= 1'b0;
            SystolicRead   <= 1'b0;
            SystolicWriteA <= 1'b0;
            SystolicWriteB <= 1'b0;

            // Capture AW channel.
            if(aw_fire) begin
                awaddr_reg <= syst_write_addr;
                aw_pending <= 1'b1;
            end

            // Capture W channel.
            if(w_fire) begin
                wdata_reg <= syst_write_data;
                wstrb_reg <= syst_write_strb;
                w_pending <= 1'b1;
            end

            // Execute when both parts are available.
            if((aw_pending || aw_fire) &&
               (w_pending || w_fire) &&
               !syst_write_resp_valid) begin

                // Select current-cycle values if they arrived now.
                if(aw_fire)
                    awaddr_reg <= syst_write_addr;

                if(w_fire) begin
                    wdata_reg <= syst_write_data;
                    wstrb_reg <= syst_write_strb;
                end

                // ------------------------------------
                // Matrix A
                // ------------------------------------
                if(effective_awaddr >= A_BASE && effective_awaddr < A_END) begin
                    SystolicWriteA <= 1'b1;
                    write_data <= effective_wdata;
                    write_row  <= effective_awaddr[3:2];
                end

                // ------------------------------------
                // Matrix B
                // ------------------------------------
                else if(effective_awaddr >= B_BASE && effective_awaddr < B_END) begin
                    SystolicWriteB <= 1'b1;
                    write_data <= effective_wdata;
                    write_row  <= effective_awaddr[3:2];
                end

                // ------------------------------------
                // Start
                // ------------------------------------
                else if(effective_awaddr == CTRL_ADDR) begin
                    SystolicStart <= 1'b1;
                end

                aw_pending <= 1'b0;
                w_pending <= 1'b0;

                syst_write_resp_valid <= 1'b1;
            end

            // Complete B response handshake.
            if(syst_write_resp_valid && syst_write_resp_ready)
                syst_write_resp_valid <= 1'b0;
        end
    end

    // ============================================
    // READ SIDE
    // ============================================
    reg read_pending;
    reg [4:0] read_index_reg;

    wire read_fire;

    assign syst_read_addr_ready =
        !read_pending && !syst_read_data_valid;

    assign read_fire =
        syst_read_addr_valid && syst_read_addr_ready;

    assign syst_read_resp = 2'b00;

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            read_pending <= 1'b0;
            read_index_reg <= 5'd0;
            syst_read_data <= 32'b0;
            syst_read_data_valid <= 1'b0;
            result_index <= 5'd0;
            SystolicRead <= 1'b0;
        end
        else begin

            SystolicRead <= 1'b0;

            // Capture read request.
            if(read_fire) begin
                if((syst_read_addr >= RESULT_BASE) &&
                   (syst_read_addr < RESULT_END)) begin

                    read_index_reg <=
                        (syst_read_addr - RESULT_BASE) >> 2;

                    result_index <=
                        (syst_read_addr - RESULT_BASE) >> 2;

                    read_pending <= 1'b1;
                    SystolicRead <= 1'b1;
                end
                else begin
                    read_pending <= 1'b1;
                    read_index_reg <= 5'd0;
                    result_index <= 5'd0;
                end
            end

            // OLD IMPLEMENTATION (pre-2026-08-15 result-read timing)
            // if(read_pending && !syst_read_data_valid) begin
            //     if(read_index_reg < 5'd16)
            //         syst_read_data <= systolic_read_data;
            //     else
            //         syst_read_data <= 32'hDEADBEEF;
            //     syst_read_data_valid <= 1'b1;
            //     read_pending <= 1'b0;
            // end

            // ============================================================
            // NEW AXI DEBUG/FIX - 2026-08-15
            // OLD IMPLEMENTATION ABOVE KEPT FOR HISTORY
            // ============================================================
            // A normal lw to the result window must wait until the systolic
            // operation has committed its final result-SRAM write.
            if(read_pending && !syst_read_data_valid && !systolic_busy) begin

                if(read_index_reg < 5'd16)
                    syst_read_data <= systolic_read_data;
                else
                    syst_read_data <= 32'hDEADBEEF;

                syst_read_data_valid <= 1'b1;
                read_pending <= 1'b0;
            end

            // Complete read response.
            if(syst_read_data_valid && syst_read_data_ready)
                syst_read_data_valid <= 1'b0;
        end
    end

endmodule
