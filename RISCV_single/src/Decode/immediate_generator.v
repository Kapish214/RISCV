// module imm_gen(
//     input [31:0] instruction,
//     output reg [31:0] immediate
// );

// wire [6:0] opcode;
// assign opcode = instruction[6:0];

// always @(*) begin
//     case(opcode)
//         7'b0010011: immediate = {{20{instruction[31]}}, instruction[31:20]};
//         7'b0000011: immediate = {{20{instruction[31]}}, instruction[31:20]};
//         7'b1100111: immediate = {{20{instruction[31]}}, instruction[31:20]};
//         7'b0100011: immediate = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
//         7'b1100011: immediate = {{20{instruction[31]}}, instruction[7], instruction[30:25], instruction[11:8], 1'b0};
//         7'b0110111: immediate = {instruction[31:12], 12'b0};
//         7'b0010111: immediate = {instruction[31:12], 12'b0};
//         7'b1101111: immediate = {{12{instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0};
//         default: immediate = 32'b0;

//     endcase
// end

// endmodule
module imm_gen(
    input [31:0] instruction,
    output reg [31:0] immediate
);

wire [6:0] opcode;
assign opcode = instruction[6:0];

always @(*) begin
    case(opcode)
        7'b0010011: immediate = {{20{instruction[31]}}, instruction[31:20]}; // I-Type
        7'b0000011: immediate = {{20{instruction[31]}}, instruction[31:20]}; // Loads
        7'b1100111: immediate = {{20{instruction[31]}}, instruction[31:20]}; // JALR
        7'b0100011: immediate = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]}; // S-Type
        7'b1100011: immediate = {{20{instruction[31]}}, instruction[7], instruction[30:25], instruction[11:8], 1'b0}; // B-Type
        7'b0110111: immediate = {instruction[31:12], 12'b0}; // LUI - U-Type
        7'b0010111: immediate = {instruction[31:12], 12'b0}; // AUIPC - U-Type
        7'b1101111: immediate = {{12{instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0}; // JAL - J-Type
        default: immediate = 32'b0;
    endcase
end

endmodule