// Preserve the internal hierarchy for synthesis. All top-level ports are inputs.
(* DONT_TOUCH = "TRUE", KEEP_HIERARCHY = "TRUE" *)
module top(
    input wire clk,
    input wire rst
);

    // =========================================================
    // CPU MEMORY INTERFACE
    // =========================================================
    wire        MemRead;
    wire        MemWrite;
    wire [31:0] address;
    wire [31:0] write_data;
    wire [31:0] read_data;
    wire        stall;
    wire [31:0] mem_pc;
    wire        cpu_read_done;
    wire        cpu_write_done;

    // =========================================================
    // INTERCONNECT CONTROLLER -> AXI INTERCONNECT
    // =========================================================

    wire [31:0] master_read_addr;
    wire        master_read_addr_valid;
    wire        master_read_addr_ready;

    wire [31:0] master_read_data;
    wire [1:0]  master_read_resp;
    wire        master_read_data_valid;
    wire        master_read_data_ready;

    wire [31:0] master_write_addr;
    wire        master_write_addr_valid;
    wire        master_write_addr_ready;

    wire [31:0] master_write_data;
    wire [3:0]  master_write_strb;
    wire        master_write_data_valid;
    wire        master_write_data_ready;

    wire [1:0]  master_write_resp;
    wire        master_write_resp_valid;
    wire        master_write_resp_ready;

    // =========================================================
    // AXI -> MEMORY CONTROLLER
    // =========================================================

    wire [31:0] mem_awaddr;
    wire        mem_awvalid;
    wire        mem_awready;

    wire [31:0] mem_wdata;
    wire        mem_wvalid;
    wire        mem_wready;

    wire [1:0]  mem_bresp;
    wire        mem_bvalid;
    wire        mem_bready;

    wire [31:0] mem_araddr;
    wire        mem_arvalid;
    wire        mem_arready;

    wire [31:0] mem_rdata;
    wire [1:0]  mem_rresp;
    wire        mem_rvalid;
    wire        mem_rready;

    // =========================================================
    // AXI -> SYSTOLIC AXI SLAVE
    // =========================================================

    wire [31:0] sys_awaddr;
    wire        sys_awvalid;
    wire        sys_awready;

    wire [31:0] sys_wdata;
    wire        sys_wvalid;
    wire        sys_wready;

    wire [1:0]  sys_bresp;
    wire        sys_bvalid;
    wire        sys_bready;

    wire [31:0] sys_araddr;
    wire        sys_arvalid;
    wire        sys_arready;

    wire [31:0] sys_rdata;
    wire [1:0]  sys_rresp;
    wire        sys_rvalid;
    wire        sys_rready;

    wire        systolic_start;
    wire        systolic_busy;
    wire [31:0] systolic_result_data;

    // Internal observation taps retained for future debug/ILA use.  They are
    // deliberately wires, not top-level ports, so they consume no FPGA I/O.
    wire        dbg_reset_active;
    wire [31:0] dbg_cpu_mem_addr;
    wire        dbg_cpu_mem_read;
    wire        dbg_cpu_mem_write;
    wire [31:0] dbg_cpu_mem_write_data;
    wire [31:0] dbg_cpu_mem_read_data;
    wire        dbg_cpu_stall;

    wire [31:0] dbg_axi_m_awaddr;
    wire        dbg_axi_m_awvalid;
    wire        dbg_axi_m_awready;
    wire [31:0] dbg_axi_m_wdata;
    wire        dbg_axi_m_wvalid;
    wire        dbg_axi_m_wready;
    wire [1:0]  dbg_axi_m_bresp;
    wire        dbg_axi_m_bvalid;
    wire        dbg_axi_m_bready;
    wire [31:0] dbg_axi_m_araddr;
    wire        dbg_axi_m_arvalid;
    wire        dbg_axi_m_arready;
    wire [31:0] dbg_axi_m_rdata;
    wire        dbg_axi_m_rvalid;
    wire        dbg_axi_m_rready;

    wire [31:0] dbg_systolic_awaddr;
    wire        dbg_systolic_awvalid;
    wire        dbg_systolic_awready;
    wire [31:0] dbg_systolic_wdata;
    wire        dbg_systolic_wvalid;
    wire        dbg_systolic_wready;
    wire        dbg_systolic_bvalid;
    wire [31:0] dbg_systolic_araddr;
    wire        dbg_systolic_arvalid;
    wire        dbg_systolic_arready;
    wire [31:0] dbg_systolic_rdata;
    wire        dbg_systolic_rvalid;

    wire        dbg_systolic_start;
    wire        dbg_systolic_busy;
    wire [31:0] dbg_systolic_result_data;

    // These observation outputs are continuous taps of the existing design
    // nets; they do not participate in the request or response logic.
    assign dbg_reset_active       = rst;
    assign dbg_cpu_mem_addr       = address;
    assign dbg_cpu_mem_read       = MemRead;
    assign dbg_cpu_mem_write      = MemWrite;
    assign dbg_cpu_mem_write_data = write_data;
    assign dbg_cpu_mem_read_data  = read_data;
    assign dbg_cpu_stall          = stall;

    assign dbg_axi_m_awaddr  = master_write_addr;
    assign dbg_axi_m_awvalid = master_write_addr_valid;
    assign dbg_axi_m_awready = master_write_addr_ready;
    assign dbg_axi_m_wdata   = master_write_data;
    assign dbg_axi_m_wvalid  = master_write_data_valid;
    assign dbg_axi_m_wready  = master_write_data_ready;
    assign dbg_axi_m_bresp   = master_write_resp;
    assign dbg_axi_m_bvalid  = master_write_resp_valid;
    assign dbg_axi_m_bready  = master_write_resp_ready;
    assign dbg_axi_m_araddr  = master_read_addr;
    assign dbg_axi_m_arvalid = master_read_addr_valid;
    assign dbg_axi_m_arready = master_read_addr_ready;
    assign dbg_axi_m_rdata   = master_read_data;
    assign dbg_axi_m_rvalid  = master_read_data_valid;
    assign dbg_axi_m_rready  = master_read_data_ready;

    assign dbg_systolic_awaddr  = sys_awaddr;
    assign dbg_systolic_awvalid = sys_awvalid;
    assign dbg_systolic_awready = sys_awready;
    assign dbg_systolic_wdata   = sys_wdata;
    assign dbg_systolic_wvalid  = sys_wvalid;
    assign dbg_systolic_wready  = sys_wready;
    assign dbg_systolic_bvalid  = sys_bvalid;
    assign dbg_systolic_araddr  = sys_araddr;
    assign dbg_systolic_arvalid = sys_arvalid;
    assign dbg_systolic_arready = sys_arready;
    assign dbg_systolic_rdata   = sys_rdata;
    assign dbg_systolic_rvalid  = sys_rvalid;

    assign dbg_systolic_start       = systolic_start;
    assign dbg_systolic_busy        = systolic_busy;
    assign dbg_systolic_result_data = systolic_result_data;

    // =========================================================
    // CPU
    // =========================================================

    (* DONT_TOUCH = "TRUE", KEEP_HIERARCHY = "TRUE" *)
    processor_pipeline processor_inst(
        .clk(clk),
        .rst(rst),

        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .mem_address(address),
        .mem_write_data(write_data),
        .mem_read_data(read_data),
        .mem_stall(stall),
        .mem_read_done(cpu_read_done),
        .mem_write_done(cpu_write_done),
        .mem_pc(mem_pc)
    );

    // =========================================================
    // CPU MEMORY REQUEST -> AXI MASTER
    // =========================================================

    (* DONT_TOUCH = "TRUE", KEEP_HIERARCHY = "TRUE" *)
    interconnect_controller interconnect_ctrl_inst(
        .clk(clk),
        .rst(rst),

        .cpu_mem_read(MemRead),
        .cpu_mem_write(MemWrite),
        .cpu_mem_address(address),
        .cpu_mem_write_data(write_data),
        .cpu_mem_write_strb(4'b1111),

        .cpu_read_data(read_data),
        .cpu_read_done(cpu_read_done),
        .cpu_write_done(cpu_write_done),
        .cpu_busy(stall),

        .master_read_addr(master_read_addr),
        .master_read_addr_valid(master_read_addr_valid),
        .master_read_addr_ready(master_read_addr_ready),

        .master_read_data(master_read_data),
        .master_read_resp(master_read_resp),
        .master_read_data_valid(master_read_data_valid),
        .master_read_data_ready(master_read_data_ready),

        .master_write_addr(master_write_addr),
        .master_write_addr_valid(master_write_addr_valid),
        .master_write_addr_ready(master_write_addr_ready),

        .master_write_data(master_write_data),
        .master_write_strb(master_write_strb),
        .master_write_data_valid(master_write_data_valid),
        .master_write_data_ready(master_write_data_ready),

        .master_write_resp(master_write_resp),
        .master_write_resp_valid(master_write_resp_valid),
        .master_write_resp_ready(master_write_resp_ready)
    );

    // =========================================================
    // AXI INTERCONNECT
    // =========================================================

    (* DONT_TOUCH = "TRUE", KEEP_HIERARCHY = "TRUE" *)
    axi_interconnect axi_interconnect_inst(
        .clk(clk),
        .rst(rst),

        // MASTER FROM CPU/INTERCONNECT CONTROLLER
        .s_axi_awaddr(master_write_addr),
        .s_axi_awvalid(master_write_addr_valid),
        .s_axi_awready(master_write_addr_ready),

        .s_axi_wdata(master_write_data),
        .s_axi_wvalid(master_write_data_valid),
        .s_axi_wready(master_write_data_ready),

        .s_axi_bresp(master_write_resp),
        .s_axi_bvalid(master_write_resp_valid),
        .s_axi_bready(master_write_resp_ready),

        .s_axi_araddr(master_read_addr),
        .s_axi_arvalid(master_read_addr_valid),
        .s_axi_arready(master_read_addr_ready),

        .s_axi_rdata(master_read_data),
        .s_axi_rresp(master_read_resp),
        .s_axi_rvalid(master_read_data_valid),
        .s_axi_rready(master_read_data_ready),

        // MEMORY SLAVE
        .m0_axi_awaddr(mem_awaddr),
        .m0_axi_awvalid(mem_awvalid),
        .m0_axi_awready(mem_awready),

        .m0_axi_wdata(mem_wdata),
        .m0_axi_wvalid(mem_wvalid),
        .m0_axi_wready(mem_wready),

        .m0_axi_bresp(mem_bresp),
        .m0_axi_bvalid(mem_bvalid),
        .m0_axi_bready(mem_bready),

        .m0_axi_araddr(mem_araddr),
        .m0_axi_arvalid(mem_arvalid),
        .m0_axi_arready(mem_arready),

        .m0_axi_rdata(mem_rdata),
        .m0_axi_rresp(mem_rresp),
        .m0_axi_rvalid(mem_rvalid),
        .m0_axi_rready(mem_rready),

        // SYSTOLIC SLAVE
        .m1_axi_awaddr(sys_awaddr),
        .m1_axi_awvalid(sys_awvalid),
        .m1_axi_awready(sys_awready),

        .m1_axi_wdata(sys_wdata),
        .m1_axi_wvalid(sys_wvalid),
        .m1_axi_wready(sys_wready),

        .m1_axi_bresp(sys_bresp),
        .m1_axi_bvalid(sys_bvalid),
        .m1_axi_bready(sys_bready),

        .m1_axi_araddr(sys_araddr),
        .m1_axi_arvalid(sys_arvalid),
        .m1_axi_arready(sys_arready),

        .m1_axi_rdata(sys_rdata),
        .m1_axi_rresp(sys_rresp),
        .m1_axi_rvalid(sys_rvalid),
        .m1_axi_rready(sys_rready)
    );

    // =========================================================
    // MEMORY CONTROLLER
    // =========================================================

    (* DONT_TOUCH = "TRUE", KEEP_HIERARCHY = "TRUE" *)
    memory_controller memory_controller_inst(
        .clk(clk),
        .rst(rst),

        .mem_read_addr(mem_araddr),
        .mem_read_addr_valid(mem_arvalid),
        .mem_read_addr_ready(mem_arready),

        .mem_read_data(mem_rdata),
        .mem_read_resp(mem_rresp),
        .mem_read_data_valid(mem_rvalid),
        .mem_read_data_ready(mem_rready),

        .mem_write_addr(mem_awaddr),
        .mem_write_addr_valid(mem_awvalid),
        .mem_write_addr_ready(mem_awready),

        .mem_write_data(mem_wdata),
        .mem_write_strb(4'b1111),
        .mem_write_data_valid(mem_wvalid),
        .mem_write_data_ready(mem_wready),

        .mem_write_resp(mem_bresp),
        .mem_write_resp_valid(mem_bvalid),
        .mem_write_resp_ready(mem_bready),

        .memory_busy()
    );

    // =========================================================
    // SYSTOLIC AXI SLAVE
    // =========================================================

    (* DONT_TOUCH = "TRUE", KEEP_HIERARCHY = "TRUE" *)
    systolic_axi_slave systolic_axi_slave_inst(
        .clk(clk),
        .rst(rst),

        .syst_read_addr(sys_araddr),
        .syst_read_addr_valid(sys_arvalid),
        .syst_read_addr_ready(sys_arready),

        .syst_read_data(sys_rdata),
        .syst_read_resp(sys_rresp),
        .syst_read_data_valid(sys_rvalid),
        .syst_read_data_ready(sys_rready),

        .syst_write_addr(sys_awaddr),
        .syst_write_addr_valid(sys_awvalid),
        .syst_write_addr_ready(sys_awready),

        .syst_write_data(sys_wdata),
        .syst_write_strb(4'b1111),
        .syst_write_data_valid(sys_wvalid),
        .syst_write_data_ready(sys_wready),

        .syst_write_resp(sys_bresp),
        .syst_write_resp_valid(sys_bvalid),
        .syst_write_resp_ready(sys_bready),

        .debug_systolic_start(systolic_start),
        .debug_systolic_busy(systolic_busy),
        .debug_systolic_result_data(systolic_result_data)
    );

endmodule
