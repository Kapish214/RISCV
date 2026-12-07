module matrixA_sram(
    input clk,
    input we,             // NEW: enables row write from processor (SWRA)
    input [1:0] waddr,    // NEW: row index (0-3), decoded from rs2[1:0]
    input [31:0] wdata,   // NEW: packed row {col3,col2,col1,col0}, from rs1
    output [127:0] bulk_data_out
);
    reg [7:0] mem [0:15];

    initial begin
        $readmemh("systolic_array/matrixA.mem", mem); // kept as default/test data, now overwritable at runtime
    end

    always @(posedge clk) begin
        if (we) begin
            // NEW: unpack one 32-bit row write into 4 byte-wide SRAM elements
            mem[{waddr, 2'b00}] <= wdata[7:0];
            mem[{waddr, 2'b01}] <= wdata[15:8];
            mem[{waddr, 2'b10}] <= wdata[23:16];
            mem[{waddr, 2'b11}] <= wdata[31:24];
        end
    end

    assign bulk_data_out = { mem[15], mem[14], mem[13], mem[12], mem[11], mem[10], mem[9], mem[8],
                              mem[7], mem[6], mem[5], mem[4], mem[3], mem[2], mem[1], mem[0] }; // unchanged
endmodule