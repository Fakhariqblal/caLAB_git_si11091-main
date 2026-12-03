// addressDecoderTop.v : memory system with address decoding (Lab 8)
//   0   - 511  : Data Memory  (address[9]   = 0)
//   512 - 767  : LEDs         (address[9:8] = 2'b10)  write-only
//   768 - 1023 : Switches     (address[9:8] = 2'b11)  read-only
//                768 -> {16'b0, switches}, 772 -> {31'b0, fsmBtn}
module addressDecoderTop(
    input             clk, rst,
    input      [31:0] address,
    input             readEnable, writeEnable,
    input      [2:0]  funct3,
    input      [31:0] writeData,
    input      [15:0] switches,
    input             fsmBtn,
    output reg [31:0] readData,
    output reg [15:0] leds
);
    wire DataMemSelect = (address[9]   == 1'b0);
    wire LEDSelect     = (address[9:8] == 2'b10);
    wire SwitchSelect  = (address[9:8] == 2'b11);

    wire DataMemWrite     = writeEnable & DataMemSelect;
    wire LEDWrite         = writeEnable & LEDSelect;
    wire SwitchReadEnable = readEnable  & SwitchSelect;
    wire [31:0] memReadData;

    DataMemory dmem(.clk(clk), .MemWrite(DataMemWrite), .funct3(funct3),
                    .address(address[8:0]), .write_data(writeData),
                    .read_data(memReadData));

    always @(posedge clk or posedge rst) begin            // LED output register
        if (rst)           leds <= 16'h0000;
        else if (LEDWrite) leds <= writeData[15:0];
    end

    always @(*) begin                                     // read-data mux
        if (readEnable && DataMemSelect) readData = memReadData;
        else if (SwitchReadEnable)       readData = address[2] ? {31'b0, fsmBtn}
                                                               : {16'b0, switches};
        else                             readData = 32'h0000_0000;
    end
endmodule
