// branchAdder.v : branch / jump target = PC + (imm << 1)
// imm comes from immGen with bit 0 already dropped (imm[12:1] or imm[20:1])
module branchAdder(
    input  [31:0] PC,
    input  [31:0] imm,
    output [31:0] branchTarget
);
    assign branchTarget = PC + (imm << 1);
endmodule
