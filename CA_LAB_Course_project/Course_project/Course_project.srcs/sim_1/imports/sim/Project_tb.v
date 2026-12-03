`timescale 1ns / 1ps
// Project_tb.v : self-checking test of every supported instruction, including the
// three new ones (lui, blt, bge). Program: instr_test.mem (source: asm/instr_test.s).
// Expected values come from the instruction-set model (tools/rv32.py).
module Project_tb;
    reg         clk = 0, rst = 1, fsmBtn = 1;
    reg  [15:0] switches = 16'hA5C3;
    wire [15:0] leds;
    integer     errors = 0;

    TopLevelProcessor #(.MEM_FILE("instr_test.mem")) dut(
        .clk(clk), .rst(rst), .switches(switches), .fsmBtn(fsmBtn), .leds(leds));

    always #5 clk = ~clk;                                  // 100 MHz in simulation

    always @(posedge clk) if (!rst)
        $display("t=%0t PC=%h instr=%h ALUCtrl=%b ALU=%h PCSrc=%b WB=%h",
                 $time, dut.PC, dut.instruction, dut.ALUCtrl, dut.ALUResult, dut.PCSrc,
                 dut.WriteBackData);

    task checkReg(input [4:0] n, input [31:0] exp);
        begin
            if (dut.uRF.regs[n] !== exp) begin
                $display("FAIL  x%0d = %h, expected %h", n, dut.uRF.regs[n], exp);
                errors = errors + 1;
            end else $display("PASS  x%0d = %h", n, exp);
        end
    endtask

    initial begin
        $dumpfile("Project_tb.vcd"); $dumpvars(0, Project_tb);
        #22 rst = 0;
        #810;                                    // program halts after 61 cycles
        checkReg( 1, 32'h0000005C);
        checkReg( 3, 32'h00000005);
        checkReg( 5, 32'h0000000C);
        checkReg( 6, 32'hFFFFFFFD);
        checkReg( 7, 32'h00000009);
        checkReg( 8, 32'h0000000F);
        checkReg( 9, 32'h0000000C);
        checkReg(10, 32'hFFFFFFFD);
        checkReg(11, 32'hFFFFFFF1);
        checkReg(12, 32'h00000002);
        checkReg(13, 32'h00000030);
        checkReg(14, 32'h3FFFFFFF);
        checkReg(15, 32'hFFFFFFFD);
        checkReg(16, 32'h0000000C);
        checkReg(17, 32'hFFFFFFFD);
        checkReg(18, 32'hFFFFFFFF);
        checkReg(19, 32'h000C0C00);
        checkReg(20, 32'h00000001);
        checkReg(21, 32'h0000002A);
        checkReg(22, 32'h00000007);
        checkReg(23, 32'h0000A5C3);
        checkReg(24, 32'h00000001);
        checkReg(25, 32'h0000005C);
        checkReg(26, 32'h12345000);
        checkReg(27, 32'hFFFFF7FF);
        checkReg(28, 32'h0000002A);
        checkReg(29, 32'hFFFFFFFB);
        checkReg(30, 32'h00000003);
        checkReg(31, 32'h00000005);
        if (leds !== 16'h002A) begin
            $display("FAIL  LEDs = %h, expected 002A", leds); errors = errors + 1;
        end else $display("PASS  LEDs = %h", leds);
        if (dut.PC !== 32'h000000C8) begin
            $display("FAIL  final PC = %h, expected 000000C8", dut.PC); errors = errors + 1;
        end else $display("PASS  final PC = 000000C8 (halt loop)");
        $display("x26 lui      : %h", dut.uRF.regs[26]);
        $display("x28 blt/bge  : %0d (42 = all six branch cases correct)", dut.uRF.regs[28]);
        $display("x31 blt loop : %0d", dut.uRF.regs[31]);
        if (errors == 0) $display("==== ALL INSTRUCTION TESTS PASSED ====");
        else             $display("==== %0d CHECK(S) FAILED ====", errors);
        $finish;
    end
endmodule
