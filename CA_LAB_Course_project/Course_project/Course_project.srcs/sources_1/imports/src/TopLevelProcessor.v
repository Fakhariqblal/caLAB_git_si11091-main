// TopLevelProcessor.v : single-cycle RV32I processor (Course Project version)
// Base (Lab 11): add sub and or xor sll srl | addi | lw lh lb | sw sh sb | beq bne | jal jalr
// Added [PROJECT]: lui, blt, bge
module TopLevelProcessor #(
    parameter MEM_FILE = "program.mem"   // instruction-memory image
)(
    input         clk,
    input         rst,
    input  [15:0] switches,     // memory-mapped at 768
    input         fsmBtn,       // memory-mapped at 772 (FSM reset button for Lab 10 code)
    output [15:0] leds          // memory-mapped at 512
);
    // ---------------- internal wires ----------------
    wire [31:0] PC, PCPlus4, BranchTarget, PCSeqOrBranch, JalrTarget, PCNext;
    wire [31:0] instruction, imm;
    wire [31:0] ReadData1, ReadData2, ALUin2, ALUResult;
    wire [31:0] MemReadData, ResultData, WriteBackData;
    wire        RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch, Jump, JumpReg;
    wire [1:0]  ALUOp;
    wire [3:0]  ALUCtrl;
    wire        Zero;

    // instruction fields
    wire [6:0] opcode = instruction[6:0];
    wire [4:0] rd     = instruction[11:7];
    wire [2:0] funct3 = instruction[14:12];
    wire [4:0] rs1    = instruction[19:15];
    wire [4:0] rs2    = instruction[24:20];

    // ---------------- next-PC logic ----------------
    wire PCSrc;
    BranchControl uBRCTL (.Branch(Branch), .Jump(Jump), .JumpReg(JumpReg), .Zero(Zero),
                          .funct3(funct3), .PCSrc(PCSrc));      // [PROJECT] blt/bge
    assign JalrTarget = {ALUResult[31:1], 1'b0};            // jalr -> (rs1 + imm) & ~1

    // ---------------- FETCH ----------------
    ProgramCounter    uPC   (.clk(clk), .rst(rst), .PC_in(PCNext), .PC_out(PC));
    pcAdder           uPC4  (.PC(PC), .PC_plus4(PCPlus4));
    instructionMemory #(.OPERAND_LENGTH(31), .MEM_FILE(MEM_FILE))
                      uIMEM (.instAddress(PC), .instruction(instruction));

    // ---------------- DECODE ----------------
    MainControl  uCTRL (.opcode(opcode), .RegWrite(RegWrite), .ALUSrc(ALUSrc),
                        .MemRead(MemRead), .MemWrite(MemWrite), .MemtoReg(MemtoReg),
                        .Branch(Branch), .Jump(Jump), .JumpReg(JumpReg), .ALUOp(ALUOp));
    RegisterFile uRF   (.clk(clk), .rst(rst), .WriteEnable(RegWrite),
                        .rs1(rs1), .rs2(rs2), .rd(rd), .WriteData(WriteBackData),
                        .ReadData1(ReadData1), .ReadData2(ReadData2));
    immGen       uIMM  (.instruction(instruction), .imm(imm));

    // ---------------- EXECUTE ----------------
    mux2 #(32)   uALUSrcMux (.in0(ReadData2), .in1(imm), .sel(ALUSrc), .out(ALUin2));
    ALUControl   uALUCTRL   (.ALUOp(ALUOp), .funct3(funct3), .funct7b5(instruction[30]),
                             .ALUCtrl(ALUCtrl));
    ALU          uALU       (.A(ReadData1), .B(ALUin2), .ALUControl(ALUCtrl),
                             .ALUResult(ALUResult), .Zero(Zero));
    branchAdder  uBRADD     (.PC(PC), .imm(imm), .branchTarget(BranchTarget));
    mux2 #(32)   uPCSrcMux  (.in0(PCPlus4), .in1(BranchTarget), .sel(PCSrc),
                             .out(PCSeqOrBranch));
    mux2 #(32)   uJalrMux   (.in0(PCSeqOrBranch), .in1(JalrTarget), .sel(JumpReg),
                             .out(PCNext));

    // ---------------- MEMORY (data memory + memory-mapped I/O) ----------------
    addressDecoderTop uMEM (.clk(clk), .rst(rst), .address(ALUResult),
                            .readEnable(MemRead), .writeEnable(MemWrite), .funct3(funct3),
                            .writeData(ReadData2), .switches(switches), .fsmBtn(fsmBtn),
                            .readData(MemReadData), .leds(leds));

    // ---------------- WRITE-BACK ----------------
    mux2 #(32)   uMemToRegMux (.in0(ALUResult), .in1(MemReadData), .sel(MemtoReg),
                               .out(ResultData));
    mux2 #(32)   uLinkMux     (.in0(ResultData), .in1(PCPlus4), .sel(Jump),
                               .out(WriteBackData));
endmodule
