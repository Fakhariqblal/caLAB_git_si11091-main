// RegisterFile.v : 32 x 32 register file (Lab 7)
// x0 hard-wired to 0, two asynchronous read ports, one synchronous write port.
// On reset sp (x2) is set to 512 = top of data memory, so the stack works immediately.
module RegisterFile(
    input         clk, rst, WriteEnable,
    input  [4:0]  rs1, rs2, rd,
    input  [31:0] WriteData,
    output [31:0] ReadData1, ReadData2
);
    reg [31:0] regs [31:0];
    integer k;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (k = 0; k < 32; k = k + 1) regs[k] <= 32'h0;
            regs[2] <= 32'd512;                       // stack pointer
        end else if (WriteEnable && (rd != 5'd0))
            regs[rd] <= WriteData;
    end

    assign ReadData1 = (rs1 == 5'd0) ? 32'h0 : regs[rs1];
    assign ReadData2 = (rs2 == 5'd0) ? 32'h0 : regs[rs2];
endmodule
