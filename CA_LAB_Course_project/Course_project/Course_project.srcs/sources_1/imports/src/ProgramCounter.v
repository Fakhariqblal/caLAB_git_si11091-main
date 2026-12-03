// ProgramCounter.v : 32-bit PC register, updates on every rising clock edge
module ProgramCounter(
    input             clk,
    input             rst,        // active-high asynchronous reset
    input      [31:0] PC_in,      // next PC (from PC-select mux)
    output reg [31:0] PC_out      // current PC (to instruction memory)
);
    always @(posedge clk or posedge rst) begin
        if (rst) PC_out <= 32'h0000_0000;   // program starts at address 0
        else     PC_out <= PC_in;
    end
endmodule
