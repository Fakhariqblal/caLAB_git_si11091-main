// mux2.v : parameterised 2-to-1 multiplexer (sel = 0 -> in0, sel = 1 -> in1)
module mux2 #(parameter WIDTH = 32)(
    input  [WIDTH-1:0] in0,
    input  [WIDTH-1:0] in1,
    input              sel,
    output [WIDTH-1:0] out
);
    assign out = sel ? in1 : in0;
endmodule
