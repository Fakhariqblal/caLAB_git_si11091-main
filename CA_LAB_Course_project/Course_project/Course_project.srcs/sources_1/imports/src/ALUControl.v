// ALUControl.v : ALU control unit (Lab 9) + SLT for blt/bge and PASSB for lui [PROJECT]
module ALUControl(
    input      [1:0] ALUOp,
    input      [2:0] funct3,
    input            funct7b5,   // instruction[30]
    output reg [3:0] ALUCtrl
);
    always @(*) begin
        case (ALUOp)
            2'b00: ALUCtrl = 4'b0010;                          // ADD
            2'b01: ALUCtrl = funct3[2] ? 4'b0111               // blt/bge -> SLT  [PROJECT]
                                       : 4'b0110;              // beq/bne -> SUB
            2'b10: case (funct3)                               // R-type
                       3'b000:  ALUCtrl = funct7b5 ? 4'b0110 : 4'b0010; // SUB / ADD
                       3'b001:  ALUCtrl = 4'b1000;             // SLL
                       3'b100:  ALUCtrl = 4'b0100;             // XOR
                       3'b101:  ALUCtrl = 4'b1001;             // SRL
                       3'b110:  ALUCtrl = 4'b0001;             // OR
                       3'b111:  ALUCtrl = 4'b0000;             // AND
                       default: ALUCtrl = 4'b0010;
                   endcase
            2'b11: ALUCtrl = 4'b1010;                          // PASS B (lui) [PROJECT]
            default: ALUCtrl = 4'b0010;
        endcase
    end
endmodule
