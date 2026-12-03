// ALU.v : RV32I ALU (Lab 6). Zero is used for beq/bne.
module ALU(
    input      [31:0] A,
    input      [31:0] B,
    input      [3:0]  ALUControl,
    output reg [31:0] ALUResult,
    output            Zero
);
    always @(*) begin
        case (ALUControl)
            4'b0000: ALUResult = A & B;          // AND
            4'b0001: ALUResult = A | B;          // OR
            4'b0010: ALUResult = A + B;          // ADD (also loads/stores/addi/jalr)
            4'b0110: ALUResult = A - B;          // SUB (also beq/bne compare)
            4'b0100: ALUResult = A ^ B;          // XOR
            4'b1000: ALUResult = A << B[4:0];    // SLL
            4'b1001: ALUResult = A >> B[4:0];    // SRL
            default: ALUResult = 32'h0000_0000;
        endcase
    end
    assign Zero = (ALUResult == 32'h0000_0000);
endmodule
