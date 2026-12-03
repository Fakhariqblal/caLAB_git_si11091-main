`timescale 1ns / 1ps
// TopLevelProcessor_tb.v : runs program.mem on the processor and checks every register.
// Expected values were produced by an instruction-set model of the same program.
module TopLevelProcessor_tb;
    reg         clk = 0, rst = 1, fsmBtn = 1;
    reg  [15:0] switches = 16'hA5C3;
    wire [15:0] leds;
    integer     errors = 0;

    TopLevelProcessor dut(.clk(clk), .rst(rst), .switches(switches),
                          .fsmBtn(fsmBtn), .leds(leds));

    always #5 clk = ~clk;

    // instruction trace
    always @(posedge clk) if (!rst)
        $display("t=%0t  PC=%h  instr=%h  ALU=%h  WB=%h  RegWrite=%b",
                 $time, dut.PC, dut.instruction, dut.ALUResult, dut.WriteBackData, dut.RegWrite);

    task checkReg(input [4:0] n, input [31:0] exp);
        begin
            if (dut.uRF.regs[n] !== exp) begin
                $display("FAIL  x%0d = %h, expected %h", n, dut.uRF.regs[n], exp);
                errors = errors + 1;
            end else $display("PASS  x%0d = %h", n, exp);
        end
    endtask

    initial begin
        $dumpfile("TopLevelProcessor_tb.vcd"); $dumpvars(0, TopLevelProcessor_tb);
        #22 rst = 0;
        #500;                                  // ~50 cycles; program ends in a self-loop
        checkReg( 1, 32'h0000005C);
        checkReg( 2, 32'h00000200);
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
        if (leds !== 16'hA5C3) begin
            $display("FAIL  LEDs = %h, expected A5C3", leds); errors = errors + 1;
        end else $display("PASS  LEDs = %h", leds);
        if (dut.PC !== 32'h0000006C) begin
            $display("FAIL  final PC = %h, expected 0000006C", dut.PC); errors = errors + 1;
        end else $display("PASS  final PC = 0000006C (halt loop)");
        if (errors == 0) $display("==== PROCESSOR TEST PASSED ====");
        else             $display("==== %0d CHECK(S) FAILED ====", errors);
        $finish;
    end
endmodule
