// MainControl.v : main control unit (Lab 9) + jal/jalr + lui [PROJECT]
module MainControl(
    input      [6:0] opcode,
    output reg       RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch,
    output reg       Jump,      // jal and jalr: write PC+4 to rd
    output reg       JumpReg,   // jalr only: next PC = rs1 + imm
    output reg [1:0] ALUOp      // 00 add, 01 branch compare, 10 R-type, 11 pass B (lui)
);
    always @(*) begin
        {RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch, Jump, JumpReg} = 8'b0;
        ALUOp = 2'b00;
        case (opcode)
            7'b0110011: begin RegWrite = 1; ALUOp = 2'b10;                end // R-type
            7'b0010011: begin RegWrite = 1; ALUSrc = 1;                   end // addi
            7'b0000011: begin RegWrite = 1; ALUSrc = 1; MemRead = 1;
                              MemtoReg = 1;                               end // lw/lh/lb
            7'b0100011: begin ALUSrc = 1; MemWrite = 1;                   end // sw/sh/sb
            7'b1100011: begin Branch = 1; ALUOp = 2'b01;                  end // beq/bne/blt/bge
            7'b1101111: begin RegWrite = 1; Jump = 1;                     end // jal
            7'b1100111: begin RegWrite = 1; ALUSrc = 1; Jump = 1;
                              JumpReg = 1;                                end // jalr
            7'b0110111: begin RegWrite = 1; ALUSrc = 1; ALUOp = 2'b11;    end // lui [PROJECT]
            default: ;                                                        // NOP
        endcase
    end
endmodule
