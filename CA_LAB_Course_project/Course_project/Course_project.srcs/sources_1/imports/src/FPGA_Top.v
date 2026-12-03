// FPGA_Top.v : board wrapper (Basys 3) - divides 100 MHz to the processor clock,
// synchronises the push-buttons and connects switches / LEDs to the processor.
module FPGA_Top #(
    parameter CLK_DIV  = 50,                 // 100 MHz / (2*50) = 1 MHz processor clock
    parameter MEM_FILE = "task2a.mem"        // "task1.mem" for the Task 1 demo
)(
    input         clk,              // 100 MHz board clock (W5)
    input         btnC,             // processor reset
    input         btnU,             // FSM reset button read by software (address 772)
    input  [15:0] sw,
    output [15:0] led
);
    // ---- clock divider ----
    reg [15:0] divCnt = 0;
    reg        clk_proc = 0;
    always @(posedge clk) begin
        if (divCnt == CLK_DIV - 1) begin divCnt <= 0; clk_proc <= ~clk_proc; end
        else                              divCnt <= divCnt + 1;
    end

    // ---- 2-flop synchronisers for buttons (processor clock domain) ----
    reg [1:0] rstSync = 2'b11, btnSync = 2'b00;
    always @(posedge clk_proc) begin
        rstSync <= {rstSync[0], btnC};
        btnSync <= {btnSync[0], btnU};
    end

    TopLevelProcessor #(.MEM_FILE(MEM_FILE)) uCPU (.clk(clk_proc), .rst(rstSync[1]), .switches(sw),
                            .fsmBtn(btnSync[1]), .leds(led));
endmodule
