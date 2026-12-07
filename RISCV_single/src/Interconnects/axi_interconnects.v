// module axi_interconnect (
//     input  wire        clk,
//     input  wire        rst,

//     // Master Interface
//     input  wire [31:0] master_read_addr,
//     input  wire        master_read_addr_valid,
//     output reg         master_read_addr_ready,
//     output reg  [31:0] master_read_data,
//     output reg  [1:0]  master_read_resp,
//     output reg         master_read_data_valid,
//     input  wire        master_read_data_ready,

//     input  wire [31:0] master_write_addr,
//     input  wire        master_write_addr_valid,
//     output reg         master_write_addr_ready,
//     input  wire [31:0] master_write_data,
//     input  wire [3:0]  master_write_strb,
//     input  wire        master_write_data_valid,
//     output reg         master_write_data_ready,
//     output reg  [1:0]  master_write_resp,
//     output reg         master_write_resp_valid,
//     input  wire        master_write_resp_ready,

//     // Memory Interface
//     output reg  [31:0] mem_read_addr,
//     output reg         mem_read_addr_valid,
//     input  wire        mem_read_addr_ready,
//     input  wire [31:0] mem_read_data,
//     input  wire [1:0]  mem_read_resp,
//     input  wire        mem_read_data_valid,
//     output reg         mem_read_data_ready,

//     output reg  [31:0] mem_write_addr,
//     output reg         mem_write_addr_valid,
//     input  wire        mem_write_addr_ready,
//     output reg  [31:0] mem_write_data,
//     output reg  [3:0]  mem_write_strb,
//     output reg         mem_write_data_valid,
//     input  wire        mem_write_data_ready,
//     input  wire [1:0]  mem_write_resp,
//     input  wire        mem_write_resp_valid,
//     output reg         mem_write_resp_ready
// );

//     // ------------------------------------------------------------------
//     // This interconnect is now REGISTERED (1 clock of latency per hop)
//     // instead of purely combinational pass-through.
//     //
//     // Reason: a purely combinational pass-through here forms a real
//     // combinational ring across module boundaries:
//     //   interconnect_controller -> axi -> memory_controller -> axi -> back
//     // Even once that ring settles to a stable fixed point, this specific
//     // Icarus build keeps re-triggering the always@(*) blocks in that ring
//     // forever and simulation time never advances (confirmed: identical,
//     // unchanging signal values re-printed indefinitely). Registering the
//     // pass-through breaks the combinational cycle -- each hop now takes a
//     // real clock edge, so there is no same-timestep feedback path left.
//     // ------------------------------------------------------------------s
//     always @(posedge clk or posedge rst) begin
//         if (rst) begin
//             mem_read_addr           <= 32'b0;
//             mem_read_addr_valid     <= 1'b0;
//             master_read_addr_ready  <= 1'b0;

//             master_read_data        <= 32'b0;
//             master_read_resp        <= 2'b0;
//             master_read_data_valid  <= 1'b0;
//             mem_read_data_ready     <= 1'b0;

//             mem_write_addr          <= 32'b0;
//             mem_write_addr_valid    <= 1'b0;
//             master_write_addr_ready <= 1'b0;

//             mem_write_data          <= 32'b0;
//             mem_write_strb          <= 4'b0;
//             mem_write_data_valid    <= 1'b0;
//             master_write_data_ready <= 1'b0;

//             master_write_resp       <= 2'b0;
//             master_write_resp_valid <= 1'b0;
//             mem_write_resp_ready    <= 1'b0;
//         end
//         else begin
//             // Read address channel
//             mem_read_addr           <= master_read_addr;
//             mem_read_addr_valid     <= master_read_addr_valid;
//             master_read_addr_ready  <= mem_read_addr_ready;

//             // Read data channel
//             master_read_data        <= mem_read_data;
//             master_read_resp        <= mem_read_resp;
//             master_read_data_valid  <= mem_read_data_valid;
//             mem_read_data_ready     <= master_read_data_ready;

//             // Write address channel
//             mem_write_addr          <= master_write_addr;
//             mem_write_addr_valid    <= master_write_addr_valid;
//             master_write_addr_ready <= mem_write_addr_ready;

//             // Write data channel
//             mem_write_data          <= master_write_data;
//             mem_write_strb          <= master_write_strb;
//             mem_write_data_valid    <= master_write_data_valid;
//             master_write_data_ready <= mem_write_data_ready;

//             // Write response channel
//             master_write_resp       <= mem_write_resp;
//             master_write_resp_valid <= mem_write_resp_valid;
//             mem_write_resp_ready    <= master_write_resp_ready;
//         end
//     end

// // endmodule
// module axi_interconnect (
//     input  wire        clk,
//     input  wire        rst,

//     // ==========================================
//     // Master Interface (From interconnect_controller)
//     // ==========================================
//     input  wire [31:0] master_read_addr,
//     input  wire        master_read_addr_valid,
//     output reg         master_read_addr_ready,
//     output reg  [31:0] master_read_data,
//     output reg  [1:0]  master_read_resp,
//     output reg         master_read_data_valid,
//     input  wire        master_read_data_ready,

//     input  wire [31:0] master_write_addr,
//     input  wire        master_write_addr_valid,
//     output reg         master_write_addr_ready,
//     input  wire [31:0] master_write_data,
//     input  wire [3:0]  master_write_strb,
//     input  wire        master_write_data_valid,
//     output reg         master_write_data_ready,
//     output reg  [1:0]  master_write_resp,
//     output reg         master_write_resp_valid,
//     input  wire        master_write_resp_ready,

//     // ==========================================
//     // Slave 0: Memory Interface
//     // ==========================================
//     output reg  [31:0] mem_read_addr,
//     output reg         mem_read_addr_valid,
//     input  wire        mem_read_addr_ready,
//     input  wire [31:0] mem_read_data,
//     input  wire [1:0]  mem_read_resp,
//     input  wire        mem_read_data_valid,
//     output reg         mem_read_data_ready,

//     output reg  [31:0] mem_write_addr,
//     output reg         mem_write_addr_valid,
//     input  wire        mem_write_addr_ready,
//     output reg  [31:0] mem_write_data,
//     output reg  [3:0]  mem_write_strb,
//     output reg         mem_write_data_valid,
//     input  wire        mem_write_data_ready,
//     input  wire [1:0]  mem_write_resp,
//     input  wire        mem_write_resp_valid,
//     output reg         mem_write_resp_ready,

//     // ==========================================
//     // Slave 1: Systolic Array Interface
//     // ==========================================
//     output reg  [31:0] syst_read_addr,
//     output reg         syst_read_addr_valid,
//     input  wire        syst_read_addr_ready,
//     input  wire [31:0] syst_read_data,
//     input  wire [1:0]  syst_read_resp,
//     input  wire        syst_read_data_valid,
//     output reg         syst_read_data_ready,

//     output reg  [31:0] syst_write_addr,
//     output reg         syst_write_addr_valid,
//     input  wire        syst_write_addr_ready,
//     output reg  [31:0] syst_write_data,
//     output reg  [3:0]  syst_write_strb,
//     output reg         syst_write_data_valid,
//     input  wire        syst_write_data_ready,
//     input  wire [1:0]  syst_write_resp,
//     input  wire        syst_write_resp_valid,
//     output reg         syst_write_resp_ready
// );

//     // ------------------------------------------------------------------
//     // Address Decoding: 0x8xxx_xxxx -> Systolic Array, else -> Memory
//     // ------------------------------------------------------------------
//     wire sel_systolic_r = (master_read_addr[31:28] == 4'h8);
//     wire sel_systolic_w = (master_write_addr[31:28] == 4'h8);

//     // Track which slave is actively servicing a transaction to route the response
//     reg target_r; // 0 = Memory, 1 = Systolic
//     reg target_w; // 0 = Memory, 1 = Systolic

//     always @(posedge clk or posedge rst) begin
//         if (rst) begin
//             target_r <= 1'b0;
//             target_w <= 1'b0;

//             mem_read_addr          <= 32'b0;
//             mem_read_addr_valid    <= 1'b0;
//             syst_read_addr         <= 32'b0;
//             syst_read_addr_valid   <= 1'b0;
//             master_read_addr_ready <= 1'b0;

//             master_read_data       <= 32'b0;
//             master_read_resp       <= 2'b0;
//             master_read_data_valid <= 1'b0;
//             mem_read_data_ready    <= 1'b0;
//             syst_read_data_ready   <= 1'b0;

//             mem_write_addr         <= 32'b0;
//             mem_write_addr_valid   <= 1'b0;
//             syst_write_addr        <= 32'b0;
//             syst_write_addr_valid  <= 1'b0;
//             master_write_addr_ready<= 1'b0;

//             mem_write_data         <= 32'b0;
//             mem_write_strb         <= 4'b0;
//             mem_write_data_valid   <= 1'b0;
//             syst_write_data        <= 32'b0;
//             syst_write_strb        <= 4'b0;
//             syst_write_data_valid  <= 1'b0;
//             master_write_data_ready<= 1'b0;

//             master_write_resp      <= 2'b0;
//             master_write_resp_valid<= 1'b0;
//             mem_write_resp_ready   <= 1'b0;
//             syst_write_resp_ready  <= 1'b0;
//         end
//         else begin
//             // Latch targets when an address is accepted
//             if (master_read_addr_valid)  target_r <= sel_systolic_r;
//             if (master_write_addr_valid) target_w <= sel_systolic_w;

//             // --- Read Address Channel (Demux) ---
//             mem_read_addr         <= master_read_addr;
//             syst_read_addr        <= master_read_addr;
//             mem_read_addr_valid   <= master_read_addr_valid && !sel_systolic_r;
//             syst_read_addr_valid  <= master_read_addr_valid && sel_systolic_r;

//             // Send ready back from the targeted slave
//             master_read_addr_ready <= sel_systolic_r ? syst_read_addr_ready : mem_read_addr_ready;

//             // --- Read Data Channel (Mux) ---
//             master_read_data       <= target_r ? syst_read_data : mem_read_data;
//             master_read_resp       <= target_r ? syst_read_resp : mem_read_resp;
//             master_read_data_valid <= target_r ? syst_read_data_valid : mem_read_data_valid;

//             // Route data ready to the targeted slave
//             mem_read_data_ready  <= master_read_data_ready && !target_r;
//             syst_read_data_ready <= master_read_data_ready && target_r;

//             // --- Write Address Channel (Demux) ---
//             mem_write_addr        <= master_write_addr;
//             syst_write_addr       <= master_write_addr;
//             mem_write_addr_valid  <= master_write_addr_valid && !sel_systolic_w;
//             syst_write_addr_valid <= master_write_addr_valid && sel_systolic_w;

//             // Send ready back from the targeted slave
//             master_write_addr_ready <= sel_systolic_w ? syst_write_addr_ready : mem_write_addr_ready;

//             // --- Write Data Channel (Demux) ---
//             mem_write_data        <= master_write_data;
//             syst_write_data       <= master_write_data;
//             mem_write_strb        <= master_write_strb;
//             syst_write_strb       <= master_write_strb;

//             mem_write_data_valid  <= master_write_data_valid && !sel_systolic_w;
//             syst_write_data_valid <= master_write_data_valid && sel_systolic_w;

//             // Send ready back from the targeted slave
//             master_write_data_ready <= sel_systolic_w ? syst_write_data_ready : mem_write_data_ready;

//             // --- Write Response Channel (Mux) ---
//             master_write_resp       <= target_w ? syst_write_resp : mem_write_resp;
//             master_write_resp_valid <= target_w ? syst_write_resp_valid : mem_write_resp_valid;

//             // Route resp ready to the targeted slave
//             mem_write_resp_ready  <= master_write_resp_ready && !target_w;
//             syst_write_resp_ready <= master_write_resp_ready && target_w;
//         end
//     end
// // endmodule`timescale 1ns / 1ps
// module axi_interconnect(
//     input wire clk,
//     input wire rst,

//     // ============================================
//     // MASTER: interconnect_controller
//     // ============================================
//     input wire [31:0] s_axi_awaddr,
//     input wire s_axi_awvalid,
//     output wire s_axi_awready,

//     input wire [31:0] s_axi_wdata,
//     input wire s_axi_wvalid,
//     output wire s_axi_wready,

//     output wire [1:0] s_axi_bresp,
//     output wire s_axi_bvalid,
//     input wire s_axi_bready,

//     input wire [31:0] s_axi_araddr,
//     input wire s_axi_arvalid,
//     output wire s_axi_arready,

//     output wire [31:0] s_axi_rdata,
//     output wire [1:0] s_axi_rresp,
//     output wire s_axi_rvalid,
//     input wire s_axi_rready,

//     // ============================================
//     // SLAVE 0: MEMORY
//     // ============================================
//     output wire [31:0] m0_axi_awaddr,
//     output wire m0_axi_awvalid,
//     input wire m0_axi_awready,

//     output wire [31:0] m0_axi_wdata,
//     output wire m0_axi_wvalid,
//     input wire m0_axi_wready,

//     input wire [1:0] m0_axi_bresp,
//     input wire m0_axi_bvalid,
//     output wire m0_axi_bready,

//     output wire [31:0] m0_axi_araddr,
//     output wire m0_axi_arvalid,
//     input wire m0_axi_arready,

//     input wire [31:0] m0_axi_rdata,
//     input wire [1:0] m0_axi_rresp,
//     input wire m0_axi_rvalid,
//     output wire m0_axi_rready,

//     // ============================================
//     // SLAVE 1: SYSTOLIC
//     // ============================================
//     output wire [31:0] m1_axi_awaddr,
//     output wire m1_axi_awvalid,
//     input wire m1_axi_awready,

//     output wire [31:0] m1_axi_wdata,
//     output wire m1_axi_wvalid,
//     input wire m1_axi_wready,

//     input wire [1:0] m1_axi_bresp,
//     input wire m1_axi_bvalid,
//     output wire m1_axi_bready,

//     output wire [31:0] m1_axi_araddr,
//     output wire m1_axi_arvalid,
//     input wire m1_axi_arready,

//     input wire [31:0] m1_axi_rdata,
//     input wire [1:0] m1_axi_rresp,
//     input wire m1_axi_rvalid,
//     output wire m1_axi_rready
// );

//     wire write_to_sys_now;
//     wire read_to_sys_now;

//     reg write_to_sys;
//     reg read_to_sys;

//     assign write_to_sys_now = (s_axi_awaddr[31:28] == 4'h8);
//     assign read_to_sys_now  = (s_axi_araddr[31:28] == 4'h8);

//     // Remember which slave owns the transaction.
//     always @(posedge clk or posedge rst) begin
//         if(rst) begin
//             write_to_sys <= 1'b0;
//             read_to_sys  <= 1'b0;
//         end
//         else begin
//             if(s_axi_awvalid && s_axi_awready)
//                 write_to_sys <= write_to_sys_now;

//             if(s_axi_arvalid && s_axi_arready)
//                 read_to_sys <= read_to_sys_now;
//         end
//     end

//     // ============================================
//     // WRITE ADDRESS
//     // ============================================
//     assign m0_axi_awaddr  = s_axi_awaddr;
//     assign m1_axi_awaddr  = s_axi_awaddr;

//     assign m0_axi_awvalid = s_axi_awvalid && !write_to_sys_now;
//     assign m1_axi_awvalid = s_axi_awvalid &&  write_to_sys_now;

//     assign s_axi_awready =
//         write_to_sys_now ? m1_axi_awready :
//                            m0_axi_awready;

//     // ============================================
//     // WRITE DATA
//     // ============================================
//     assign m0_axi_wdata = s_axi_wdata;
//     assign m1_axi_wdata = s_axi_wdata;

//     assign m0_axi_wvalid = s_axi_wvalid && !write_to_sys_now;
//     assign m1_axi_wvalid = s_axi_wvalid &&  write_to_sys_now;

//     assign s_axi_wready =
//         write_to_sys_now ? m1_axi_wready :
//                            m0_axi_wready;

//     // ============================================
//     // WRITE RESPONSE
//     // ============================================
//     assign s_axi_bresp =
//         write_to_sys ? m1_axi_bresp :
//                        m0_axi_bresp;

//     assign s_axi_bvalid =
//         write_to_sys ? m1_axi_bvalid :
//                        m0_axi_bvalid;

//     assign m0_axi_bready = s_axi_bready && !write_to_sys;
//     assign m1_axi_bready = s_axi_bready &&  write_to_sys;

//     // ============================================
//     // READ ADDRESS
//     // ============================================
//     assign m0_axi_araddr = s_axi_araddr;
//     assign m1_axi_araddr = s_axi_araddr;

//     assign m0_axi_arvalid = s_axi_arvalid && !read_to_sys_now;
//     assign m1_axi_arvalid = s_axi_arvalid &&  read_to_sys_now;

//     assign s_axi_arready =
//         read_to_sys_now ? m1_axi_arready :
//                           m0_axi_arready;

//     // ============================================
//     // READ RESPONSE
//     // ============================================
//     assign s_axi_rdata =
//         read_to_sys ? m1_axi_rdata :
//                       m0_axi_rdata;

//     assign s_axi_rresp =
//         read_to_sys ? m1_axi_rresp :
//                       m0_axi_rresp;

//     assign s_axi_rvalid =
//         read_to_sys ? m1_axi_rvalid :
//                       m0_axi_rvalid;

//     assign m0_axi_rready = s_axi_rready && !read_to_sys;
//     assign m1_axi_rready = s_axi_rready &&  read_to_sys;

// endmodule
module axi_interconnect(
    input wire clk,
    input wire rst,

    // ============================================
    // MASTER: interconnect_controller
    // ============================================
    input wire [31:0] s_axi_awaddr,
    input wire s_axi_awvalid,
    output wire s_axi_awready,

    input wire [31:0] s_axi_wdata,
    input wire s_axi_wvalid,
    output wire s_axi_wready,

    output wire [1:0] s_axi_bresp,
    output wire s_axi_bvalid,
    input wire s_axi_bready,

    input wire [31:0] s_axi_araddr,
    input wire s_axi_arvalid,
    output wire s_axi_arready,

    output wire [31:0] s_axi_rdata,
    output wire [1:0] s_axi_rresp,
    output wire s_axi_rvalid,
    input wire s_axi_rready,

    // ============================================
    // SLAVE 0: MEMORY
    // ============================================
    output wire [31:0] m0_axi_awaddr,
    output wire m0_axi_awvalid,
    input wire m0_axi_awready,

    output wire [31:0] m0_axi_wdata,
    output wire m0_axi_wvalid,
    input wire m0_axi_wready,

    input wire [1:0] m0_axi_bresp,
    input wire m0_axi_bvalid,
    output wire m0_axi_bready,

    output wire [31:0] m0_axi_araddr,
    output wire m0_axi_arvalid,
    input wire m0_axi_arready,

    input wire [31:0] m0_axi_rdata,
    input wire [1:0] m0_axi_rresp,
    input wire m0_axi_rvalid,
    output wire m0_axi_rready,

    // ============================================
    // SLAVE 1: SYSTOLIC
    // ============================================
    output wire [31:0] m1_axi_awaddr,
    output wire m1_axi_awvalid,
    input wire m1_axi_awready,

    output wire [31:0] m1_axi_wdata,
    output wire m1_axi_wvalid,
    input wire m1_axi_wready,

    input wire [1:0] m1_axi_bresp,
    input wire m1_axi_bvalid,
    output wire m1_axi_bready,

    output wire [31:0] m1_axi_araddr,
    output wire m1_axi_arvalid,
    input wire m1_axi_arready,

    input wire [31:0] m1_axi_rdata,
    input wire [1:0] m1_axi_rresp,
    input wire m1_axi_rvalid,
    output wire m1_axi_rready
);

    wire write_to_sys_now;
    wire read_to_sys_now;

    reg write_to_sys;
    reg read_to_sys;
    reg write_address_accepted;

    wire write_data_to_sys = write_address_accepted ? write_to_sys : write_to_sys_now;
    wire write_destination_known = write_address_accepted || s_axi_awvalid;

    assign write_to_sys_now = (s_axi_awaddr[31:28] == 4'h8);
    assign read_to_sys_now  = (s_axi_araddr[31:28] == 4'h8);

    // Remember which slave owns the transaction.
    always @(posedge clk or posedge rst) begin
        if(rst) begin
            write_to_sys <= 1'b0;
            write_address_accepted <= 1'b0;
            read_to_sys  <= 1'b0;
        end
        else begin
            if(s_axi_awvalid && s_axi_awready) begin
                write_to_sys <= write_to_sys_now;
                write_address_accepted <= 1'b1;
            end
            if(s_axi_bvalid && s_axi_bready)
                write_address_accepted <= 1'b0;

            if(s_axi_arvalid && s_axi_arready)
                read_to_sys <= read_to_sys_now;
        end
    end

    // ============================================
    // WRITE ADDRESS
    // ============================================
    assign m0_axi_awaddr  = s_axi_awaddr;
    assign m1_axi_awaddr  = s_axi_awaddr;

    assign m0_axi_awvalid = s_axi_awvalid && !write_to_sys_now;
    assign m1_axi_awvalid = s_axi_awvalid &&  write_to_sys_now;

    assign s_axi_awready =
        write_to_sys_now ? m1_axi_awready :
                           m0_axi_awready;

    // ============================================
    // WRITE DATA
    // ============================================
    assign m0_axi_wdata = s_axi_wdata;
    assign m1_axi_wdata = s_axi_wdata;

    // Use the current address for concurrent AW and W. After AW handshakes,
    // keep routing W to the same slave even if AWVALID drops.
    assign m0_axi_wvalid = s_axi_wvalid && write_destination_known && !write_data_to_sys;
    assign m1_axi_wvalid = s_axi_wvalid && write_destination_known &&  write_data_to_sys;

    assign s_axi_wready =
        write_destination_known && (write_data_to_sys ? m1_axi_wready : m0_axi_wready);

    // ============================================
    // WRITE RESPONSE
    // ============================================
    assign s_axi_bresp =
        write_to_sys ? m1_axi_bresp :
                       m0_axi_bresp;

    assign s_axi_bvalid =
        write_to_sys ? m1_axi_bvalid :
                       m0_axi_bvalid;

    assign m0_axi_bready = s_axi_bready && !write_to_sys;
    assign m1_axi_bready = s_axi_bready &&  write_to_sys;

    // ============================================
    // READ ADDRESS
    // ============================================
    assign m0_axi_araddr = s_axi_araddr;
    assign m1_axi_araddr = s_axi_araddr;

    assign m0_axi_arvalid = s_axi_arvalid && !read_to_sys_now;
    assign m1_axi_arvalid = s_axi_arvalid &&  read_to_sys_now;

    assign s_axi_arready =
        read_to_sys_now ? m1_axi_arready :
                          m0_axi_arready;

    // ============================================
    // READ RESPONSE
    // ============================================
    assign s_axi_rdata =
        read_to_sys ? m1_axi_rdata :
                      m0_axi_rdata;

    assign s_axi_rresp =
        read_to_sys ? m1_axi_rresp :
                      m0_axi_rresp;

    assign s_axi_rvalid =
        read_to_sys ? m1_axi_rvalid :
                      m0_axi_rvalid;

    assign m0_axi_rready = s_axi_rready && !read_to_sys;
    assign m1_axi_rready = s_axi_rready &&  read_to_sys;

endmodule