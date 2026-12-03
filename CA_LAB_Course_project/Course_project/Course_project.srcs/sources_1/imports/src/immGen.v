// immGen.v : sign-extended immediate generator for RV32I
//   I-type (loads, addi, jalr) : imm[11:0]
//   S-type (stores)            : imm[11:0]
//   B-type (beq/bne/blt/bge)   : imm[12:1]  (branchAdder shifts left by 1)
//   J-type (jal)               : imm[20:1]  (branchAdder shifts left by 1)
//   U-type (lui)   [PROJECT]   : {imm[31:12], 12'b0}
module immGen(
    input      [31:0] instruction,
    output reg [31:0] imm
);
    wire [6:0] opcode = instruction[6:0];

    always @(*) begin
        case (opcode)
            7'b0000011,                                   // loads  (I-type)
            7'b0010011,                                   // addi   (I-type)
            7'b1100111:                                   // jalr   (I-type)
                imm = {{20{instruction[31]}}, instruction[31:20]};
            7'b0100011:                                   // stores (S-type)
                imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
            7'b1100011:                                   // branch (B-type)
                imm = {{20{instruction[31]}}, instruction[31], instruction[7],
                       instruction[30:25], instruction[11:8]};
            7'b1101111:                                   // jal    (J-type)
                imm = {{12{instruction[31]}}, instruction[31], instruction[19:12],
                       instruction[20], instruction[30:21]};
            7'b0110111:                                   // lui    (U-type) [PROJECT]
                imm = {instruction[31:12], 12'b0};
            default:
                imm = 32'h0000_0000;                      // R-type: no immediate
        endcase
    end
endmodule
