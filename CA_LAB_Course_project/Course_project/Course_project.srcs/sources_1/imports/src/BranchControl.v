// BranchControl.v : decides whether the next PC comes from branchAdder [PROJECT]
//   beq (000): taken if Zero           (ALU did SUB)
//   bne (001): taken if !Zero          (ALU did SUB)
//   blt (100): taken if !Zero          (ALU did SLT -> 1 when rs1 < rs2)
//   bge (101): taken if Zero           (ALU did SLT -> 0 when rs1 >= rs2)
//   => taken = Zero XOR funct3[0] XOR funct3[2]
module BranchControl(
    input        Branch, Jump, JumpReg, Zero,
    input  [2:0] funct3,
    output       PCSrc
);
    wire BranchTaken = Branch & (Zero ^ funct3[0] ^ funct3[2]);
    assign PCSrc = BranchTaken | (Jump & ~JumpReg);       // branch or jal
endmodule
