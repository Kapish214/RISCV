module reg_file(
    input clk,
    input rst,
    input [4:0] rs1,
    input [4:0] rs2,
    input [4:0] rd,
    input RegWrite,
    input [31:0] write_data,
    output [31:0] read_data1,
    output [31:0] read_data2
);

reg [31:0] registers [0:31];
integer i;

assign read_data1 =
    (RegWrite && rd!=0 && rd==rs1) ?
        write_data :
        registers[rs1];

assign read_data2 =
    (RegWrite && rd!=0 && rd==rs2) ?
        write_data :
        registers[rs2];

always @(posedge clk or posedge rst) begin
    if (rst) begin
        for (i = 0; i < 32; i = i + 1) begin
            registers[i] <= 32'b0;
        end
    end 
    else begin
        if (RegWrite) begin
            if (rd != 0) begin
                registers[rd] <= write_data;
            end
        end
    end
end

// // Debug: show only writes to x5, x6, x7
// always @(posedge clk) begin
//     if (RegWrite && rd != 0) begin
//         if (rd == 5 || rd == 6 || rd == 7) begin

//             $display(
//                 "[%0t] REG WRITE: rd=x%0d write_data=%h RegWrite=%b",
//                 $time,
//                 rd,
//                 write_data,
//                 RegWrite
//             );

//             $display(
//                 "       BEFORE: x5=%h x6=%h x7=%h",
//                 registers[5],
//                 registers[6],
//                 registers[7]
//             );

//             #1;

//             $display(
//                 "       AFTER : x5=%h x6=%h x7=%h",
//                 registers[5],
//                 registers[6],
//                 registers[7]
//             );

//         end
//     end
// end
// always @(posedge clk) begin
//     if (RegWrite && rd != 0) begin
//         $display("[%0t] REG WRITE: rd=x%0d write_data=%h OLD=%h",
//                  $time,rd,write_data,registers[rd]);

//         #1;

//         $display("[%0t] REG AFTER: x%0d=%h",
//                  $time,rd,registers[rd]);
//     end
// end
// always @(posedge clk) begin
//     $display(
//         "REGS: x0=%h x1=%h x2=%h x3=%h x4=%h x5=%h x6=%h x7=%h",
//         registers[0],
//         registers[1],
//         registers[2],
//         registers[3],
//         registers[4],
//         registers[5],
//         registers[6],
//         registers[7]
//     );

//     $display(
//         "      x8=%h x9=%h x10=%h x11=%h x12=%h x13=%h x14=%h x15=%h",
//         registers[8],
//         registers[9],
//         registers[10],
//         registers[11],
//         registers[12],
//         registers[13],
//         registers[14],
//         registers[15]
//     );

//     $display(
//         "      x16=%h x17=%h x18=%h x19=%h x20=%h x21=%h x22=%h x23=%h",
//         registers[16],
//         registers[17],
//         registers[18],
//         registers[19],
//         registers[20],
//         registers[21],
//         registers[22],
//         registers[23]
//     );

//     $display(
//         "      x24=%h x25=%h x26=%h x27=%h x28=%h x29=%h x30=%h x31=%h",
//         registers[24],
//         registers[25],
//         registers[26],
//         registers[27],
//         registers[28],
//         registers[29],
//         registers[30],
//         registers[31]
//     );
// end

endmodule