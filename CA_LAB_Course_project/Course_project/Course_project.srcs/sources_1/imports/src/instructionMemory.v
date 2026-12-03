// instructionMemory.v : 1 KB byte-addressed little-endian ROM (256 instructions)
// [PROJECT] enlarged from 256 B to 1 KB so the Task 1 / Task 2a programs fit.
module instructionMemory #(
    parameter OPERAND_LENGTH = 31,
    parameter MEM_FILE       = "program.mem"
)(
    input      [OPERAND_LENGTH:0] instAddress,
    output reg [31:0]             instruction
);
    reg  [7:0] memory [0:1023];
    wire [9:0] a = instAddress[9:0];
    integer k;

    initial begin
        for (k = 0; k < 1024; k = k + 1) memory[k] = 8'h00;
        $readmemh(MEM_FILE, memory);       // one byte per line, little-endian
    end

    always @(*)
        instruction = {memory[a + 10'd3], memory[a + 10'd2], memory[a + 10'd1], memory[a]};
endmodule
