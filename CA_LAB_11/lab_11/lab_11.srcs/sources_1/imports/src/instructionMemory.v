// instructionMemory.v : 256-byte, byte-addressed, little-endian ROM (Lab 10)
module instructionMemory #(
    parameter OPERAND_LENGTH = 31
)(
    input      [OPERAND_LENGTH:0] instAddress,
    output reg [31:0]             instruction
);
    reg [7:0] memory [0:255];
    wire [7:0] a = instAddress[7:0];
    integer k;

    initial begin
        for (k = 0; k < 256; k = k + 1) memory[k] = 8'h00;
        $readmemh("program.mem", memory);   // one byte per line, little-endian
    end

    always @(*)
        instruction = {memory[a + 8'd3], memory[a + 8'd2], memory[a + 8'd1], memory[a]};
endmodule
