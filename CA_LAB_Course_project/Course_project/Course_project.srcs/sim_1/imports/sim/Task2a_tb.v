`timescale 1ns / 1ps
// Task2a_tb.v : Task 2a - recursive Fibonacci series fib(0..10), then the n >= 25 error blink
// Uses task2a_sim.mem (short delay loops so the run takes microseconds instead of seconds).
// Every LED write is checked for VALUE and CLOCK CYCLE against the instruction-set model.
module Task2a_tb;
    reg         clk = 0, rst = 1, fsmBtn = 0;
    reg  [15:0] switches = 0;
    wire [15:0] leds;
    integer     cyc = 0, phase = 0, nWrites = 0, nExp = 0, errors = 0;
    integer     expCyc [0:13];
    reg  [15:0] expVal [0:13];

    TopLevelProcessor #(.MEM_FILE("task2a_sim.mem")) dut(
        .clk(clk), .rst(rst), .switches(switches), .fsmBtn(fsmBtn), .leds(leds));

    always #5 clk = ~clk;

    // cycle counter = index of the instruction currently executing
    always @(posedge clk) if (rst) cyc <= 0; else cyc <= cyc + 1;

    // board inputs as a function of the cycle number (same stimulus as the model)
    always @(*) begin
        case (phase)
            1: begin switches = 16'd10; fsmBtn = 1'b0; end
            2: begin switches = 16'd27; fsmBtn = 1'b0; end
            default: begin switches = 0; fsmBtn = 0; end
        endcase
    end

    // check every write to the LED address
    always @(posedge clk) if (!rst && dut.uMEM.LEDWrite) begin
        if (nWrites < nExp) begin
            if (dut.uMEM.writeData[15:0] !== expVal[nWrites] || cyc !== expCyc[nWrites]) begin
                $display("FAIL  phase %0d write %0d: LED=%h at cycle %0d, expected %h at cycle %0d",
                         phase, nWrites, dut.uMEM.writeData[15:0], cyc,
                         expVal[nWrites], expCyc[nWrites]);
                errors = errors + 1;
            end else
                $display("      phase %0d  cycle %5d  LEDs <= %h (%0d)", phase, cyc,
                         dut.uMEM.writeData[15:0], dut.uMEM.writeData[15:0]);
        end
        nWrites = nWrites + 1;
    end

    initial begin
        $dumpfile("Task2a_tb.vcd"); $dumpvars(0, Task2a_tb);
        // ---------------- phase 1: n = 10 -> fib(0)..fib(10) ----------------
        @(negedge clk) rst = 1;
        phase = 1; nWrites = 0; nExp = 14;
        expCyc[0] = 15; expVal[0] = 16'h0000;
        expCyc[1] = 34; expVal[1] = 16'h0001;
        expCyc[2] = 74; expVal[2] = 16'h0001;
        expCyc[3] = 135; expVal[3] = 16'h0002;
        expCyc[4] = 238; expVal[4] = 16'h0003;
        expCyc[5] = 404; expVal[5] = 16'h0005;
        expCyc[6] = 675; expVal[6] = 16'h0008;
        expCyc[7] = 1114; expVal[7] = 16'h000D;
        expCyc[8] = 1826; expVal[8] = 16'h0015;
        expCyc[9] = 2979; expVal[9] = 16'h0022;
        expCyc[10] = 4846; expVal[10] = 16'h0037;
        expCyc[11] = 4894; expVal[11] = 16'h0000;
        expCyc[12] = 4913; expVal[12] = 16'h0001;
        expCyc[13] = 4953; expVal[13] = 16'h0001;
        @(negedge clk); @(negedge clk) rst = 0;
        repeat (5000) @(posedge clk);
        #1;
        if (nWrites < nExp) begin
            $display("FAIL  phase 1: only %0d of %0d LED writes seen", nWrites, nExp);
            errors = errors + 1;
        end else $display("PASS  phase 1: all %0d LED writes matched", nExp);
        // ---------------- phase 2: n = 27 -> error blink 0xFFFF / 0x0000 ----------------
        @(negedge clk) rst = 1;
        phase = 2; nWrites = 0; nExp = 8;
        expCyc[0] = 9; expVal[0] = 16'hFFFF;
        expCyc[1] = 20; expVal[1] = 16'h0000;
        expCyc[2] = 39; expVal[2] = 16'hFFFF;
        expCyc[3] = 50; expVal[3] = 16'h0000;
        expCyc[4] = 69; expVal[4] = 16'hFFFF;
        expCyc[5] = 80; expVal[5] = 16'h0000;
        expCyc[6] = 99; expVal[6] = 16'hFFFF;
        expCyc[7] = 110; expVal[7] = 16'h0000;
        @(negedge clk); @(negedge clk) rst = 0;
        repeat (120) @(posedge clk);
        #1;
        if (nWrites < nExp) begin
            $display("FAIL  phase 2: only %0d of %0d LED writes seen", nWrites, nExp);
            errors = errors + 1;
        end else $display("PASS  phase 2: all %0d LED writes matched", nExp);

        if (errors == 0) $display("==== Task2a_tb: ALL CHECKS PASSED ====");
        else             $display("==== Task2a_tb: %0d CHECK(S) FAILED ====", errors);
        $finish;
    end
endmodule
