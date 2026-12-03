`timescale 1ns / 1ps
// Task1_tb.v : Task 1 FSM - countdown from 5, then countdown from 9 interrupted by the reset button
// Uses task1_sim.mem (short delay loops so the run takes microseconds instead of seconds).
// Every LED write is checked for VALUE and CLOCK CYCLE against the instruction-set model.
module Task1_tb;
    reg         clk = 0, rst = 1, fsmBtn = 0;
    reg  [15:0] switches = 0;
    wire [15:0] leds;
    integer     cyc = 0, phase = 0, nWrites = 0, nExp = 0, errors = 0;
    integer     expCyc [0:7];
    reg  [15:0] expVal [0:7];

    TopLevelProcessor #(.MEM_FILE("task1_sim.mem")) dut(
        .clk(clk), .rst(rst), .switches(switches), .fsmBtn(fsmBtn), .leds(leds));

    always #5 clk = ~clk;

    // cycle counter = index of the instruction currently executing
    always @(posedge clk) if (rst) cyc <= 0; else cyc <= cyc + 1;

    // board inputs as a function of the cycle number (same stimulus as the model)
    always @(*) begin
        case (phase)
            1: begin switches = (cyc >= 20 && cyc < 60) ? 16'd5 : 16'd0; fsmBtn = 1'b0; end
            2: begin switches = (cyc >= 20 && cyc < 140) ? 16'd9 : 16'd0; fsmBtn = (cyc >= 150 && cyc < 170) ? 1'b1 : 1'b0; end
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
        $dumpfile("Task1_tb.vcd"); $dumpvars(0, Task1_tb);
        // ---------------- phase 1: switches=5 -> countdown 5..0 ----------------
        @(negedge clk) rst = 1;
        phase = 1; nWrites = 0; nExp = 8;
        expCyc[0] = 2; expVal[0] = 16'h0000;
        expCyc[1] = 29; expVal[1] = 16'h0005;
        expCyc[2] = 60; expVal[2] = 16'h0004;
        expCyc[3] = 91; expVal[3] = 16'h0003;
        expCyc[4] = 122; expVal[4] = 16'h0002;
        expCyc[5] = 153; expVal[5] = 16'h0001;
        expCyc[6] = 184; expVal[6] = 16'h0000;
        expCyc[7] = 217; expVal[7] = 16'h0000;
        @(negedge clk); @(negedge clk) rst = 0;
        repeat (260) @(posedge clk);
        #1;
        if (nWrites < nExp) begin
            $display("FAIL  phase 1: only %0d of %0d LED writes seen", nWrites, nExp);
            errors = errors + 1;
        end else $display("PASS  phase 1: all %0d LED writes matched", nExp);
        // ---------------- phase 2: switches=9, reset button at cycle 150 ----------------
        @(negedge clk) rst = 1;
        phase = 2; nWrites = 0; nExp = 7;
        expCyc[0] = 2; expVal[0] = 16'h0000;
        expCyc[1] = 29; expVal[1] = 16'h0009;
        expCyc[2] = 60; expVal[2] = 16'h0008;
        expCyc[3] = 91; expVal[3] = 16'h0007;
        expCyc[4] = 122; expVal[4] = 16'h0006;
        expCyc[5] = 153; expVal[5] = 16'h0005;
        expCyc[6] = 168; expVal[6] = 16'h0000;
        @(negedge clk); @(negedge clk) rst = 0;
        repeat (260) @(posedge clk);
        #1;
        if (nWrites < nExp) begin
            $display("FAIL  phase 2: only %0d of %0d LED writes seen", nWrites, nExp);
            errors = errors + 1;
        end else $display("PASS  phase 2: all %0d LED writes matched", nExp);

        if (errors == 0) $display("==== Task1_tb: ALL CHECKS PASSED ====");
        else             $display("==== Task1_tb: %0d CHECK(S) FAILED ====", errors);
        $finish;
    end
endmodule
