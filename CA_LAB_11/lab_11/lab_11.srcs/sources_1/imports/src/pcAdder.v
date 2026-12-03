// pcAdder.v : computes the sequential next address PC + 4
module pcAdder(
    input  [31:0] PC,
    output [31:0] PC_plus4
);
    assign PC_plus4 = PC + 32'd4;
endmodule
