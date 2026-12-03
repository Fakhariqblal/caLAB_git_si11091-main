// DataMemory.v : 512-byte data memory (128 x 32), byte-addressed (Lab 8)
// funct3 selects word / half-word / byte access for lw, lh, lb, sw, sh, sb.
module DataMemory(
    input             clk,
    input             MemWrite,
    input      [2:0]  funct3,
    input      [8:0]  address,       // byte address inside data memory (0-511)
    input      [31:0] write_data,
    output reg [31:0] read_data
);
    reg  [31:0] mem [0:127];
    wire [6:0]  wordAddr = address[8:2];
    wire [1:0]  byteOff  = address[1:0];
    wire [31:0] word     = mem[wordAddr];
    integer k;
    initial for (k = 0; k < 128; k = k + 1) mem[k] = 32'h0;

    // synchronous write with byte lanes
    always @(posedge clk) begin
        if (MemWrite) begin
            case (funct3[1:0])
                2'b00: case (byteOff)                                  // sb
                           2'd0: mem[wordAddr][7:0]   <= write_data[7:0];
                           2'd1: mem[wordAddr][15:8]  <= write_data[7:0];
                           2'd2: mem[wordAddr][23:16] <= write_data[7:0];
                           2'd3: mem[wordAddr][31:24] <= write_data[7:0];
                       endcase
                2'b01: if (byteOff[1]) mem[wordAddr][31:16] <= write_data[15:0]; // sh
                       else            mem[wordAddr][15:0]  <= write_data[15:0];
                default: mem[wordAddr] <= write_data;                  // sw
            endcase
        end
    end

    // asynchronous read with sign extension
    reg [7:0]  rbyte;
    reg [15:0] rhalf;
    always @(*) begin
        case (byteOff)
            2'd0: rbyte = word[7:0];
            2'd1: rbyte = word[15:8];
            2'd2: rbyte = word[23:16];
            default: rbyte = word[31:24];
        endcase
        rhalf = byteOff[1] ? word[31:16] : word[15:0];
        case (funct3)
            3'b000:  read_data = {{24{rbyte[7]}},  rbyte};   // lb
            3'b001:  read_data = {{16{rhalf[15]}}, rhalf};   // lh
            default: read_data = word;                       // lw
        endcase
    end
endmodule
