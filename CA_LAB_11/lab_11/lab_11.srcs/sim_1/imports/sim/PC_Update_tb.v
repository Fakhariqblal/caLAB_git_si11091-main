`timescale 1ns / 1ps
// PC_Update_tb.v : self-checking testbench for the Task 1 PC-update datapath
//   ProgramCounter -> pcAdder (PC+4) and branchAdder (PC + imm<<1)
//   mux2 (PCSrc) selects the next PC; immGen decodes the immediate.
module PC_Update_tb;
    reg         clk = 0, rst = 1, PCSrc = 0;
    reg  [31:0] instruction = 32'h0000_0000;
    wire [31:0] PC, PC_plus4, imm, branchTarget, PC_next;
    integer     errors = 0;

    ProgramCounter uPC  (.clk(clk), .rst(rst), .PC_in(PC_next), .PC_out(PC));
    pcAdder        uPC4 (.PC(PC), .PC_plus4(PC_plus4));
    immGen         uImm (.instruction(instruction), .imm(imm));
    branchAdder    uBr  (.PC(PC), .imm(imm), .branchTarget(branchTarget));
    mux2 #(32)     uMux (.in0(PC_plus4), .in1(branchTarget), .sel(PCSrc), .out(PC_next));

    always #5 clk = ~clk;                       // 100 MHz simulation clock

    task checkPC(input [31:0] exp);
        begin
            if (PC !== exp) begin
                $display("FAIL  PC = %h, expected %h", PC, exp); errors = errors + 1;
            end else $display("PASS  PC = %h", PC);
        end
    endtask

    task checkImm(input [31:0] instr, input [31:0] exp, input [8*16-1:0] name);
        begin
            instruction = instr; #1;
            if (imm !== exp) begin
                $display("FAIL  %0s : imm = %h, expected %h", name, imm, exp);
                errors = errors + 1;
            end else $display("PASS  %0s : imm = %h (%0d)", name, imm, $signed(imm));
        end
    endtask

    initial begin
        $dumpfile("PC_Update_tb.vcd"); $dumpvars(0, PC_Update_tb);

        // ---------- 1. Reset ----------
        #12 checkPC(32'h0);
        @(negedge clk) rst = 0;

        // ---------- 2. Sequential execution: PCSrc = 0 -> PC += 4 ----------
        PCSrc = 0;
        @(posedge clk) #1 checkPC(32'h04);
        @(posedge clk) #1 checkPC(32'h08);
        @(posedge clk) #1 checkPC(32'h0C);

        // ---------- 3. Branch taken forward: beq x0,x0,+16 at PC = 0x0C ----------
        @(negedge clk) begin instruction = 32'h0000_0863; PCSrc = 1; end
        @(posedge clk) #1 checkPC(32'h1C);      // 0x0C + 16 = 0x1C

        // ---------- 4. Branch taken backward: beq x0,x0,-8 at PC = 0x1C ----------
        @(negedge clk) instruction = 32'hFE00_0CE3;
        @(posedge clk) #1 checkPC(32'h14);      // 0x1C - 8 = 0x14

        // ---------- 5. Branch NOT taken (PCSrc = 0) with branch instr present ----------
        @(negedge clk) PCSrc = 0;
        @(posedge clk) #1 checkPC(32'h18);      // falls through to PC + 4

        // ---------- 6. Immediate generation (combinational) ----------
        checkImm(32'hFFF0_0093, 32'hFFFF_FFFF, "addi -1   (I)");
        checkImm(32'h0050_0093, 32'h0000_0005, "addi 5    (I)");
        checkImm(32'h0081_2283, 32'h0000_0008, "lw 8(x2)  (I)");
        checkImm(32'hFE51_2E23, 32'hFFFF_FFFC, "sw -4(x2) (S)");
        checkImm(32'h0051_2A23, 32'h0000_0014, "sw 20(x2) (S)");
        checkImm(32'h0000_0863, 32'h0000_0008, "beq +16   (B)");   // imm[12:1] = 8
        checkImm(32'hFE00_0CE3, 32'hFFFF_FFFC, "beq -8    (B)");   // imm[12:1] = -4
        checkImm(32'h0010_00EF, 32'h0000_0400, "jal +2048 (J)");   // imm[20:1] = 1024
        checkImm(32'hFF5F_F0EF, 32'hFFFF_FFFA, "jal -12   (J)");   // imm[20:1] = -6
        checkImm(32'h0062_83B3, 32'h0000_0000, "add       (R)");   // no immediate

        // ---------- 7. Reset in the middle of execution ----------
        @(negedge clk) rst = 1; #1 checkPC(32'h0);
        @(negedge clk) rst = 0;

        #20;
        if (errors == 0) $display("==== ALL TESTS PASSED ====");
        else             $display("==== %0d TEST(S) FAILED ====", errors);
        $finish;
    end
endmodule
