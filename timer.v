//Timer: Mod-60 downcounter with synchronous load
module timer(
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state     //6-bits to represent the highest number 59
);

wire [5:0] out; //Q output wires
wire [5:0] adderY; //adder output sum wire
wire [5:0] carryWire; //adder carry wire

//Following block checks if at zero already and if so disables the adders
wire isZero;
assign isZero = ~out[0] & ~out[1] & ~out[2] & ~out[3] & ~out[4] & ~out[5];
wire adderEN;
assign adderEN = isZero ? 0 : en; //Sets the adders B input to 1 if EN is 1 and the current value store is not zero

//count/load mux that sits in front of the DFF from our lectures.
wire [5:0] dInput;
assign dInput = load ? load_value : adderY; //Bypass for loading new values. One bus for all 6 positions

//Using generate to create adders and DFFs
genvar i;
generate

    dff stopLSB_Dff(
    .D(dInput[0]),
    .clk(clk),
    .reset(rst),
    .Q(out[0])
    );
    for(i = 1; i < 6; i = i + 1) //total of 6 dff made
    begin
        dff stopDff(
        .D(dInput[i]),
        .clk(clk),
        .reset(rst),
        .Q(out[i])
        );
    end
endgenerate

//adders for counter
//Uses basic binary subtraction to subtract 1 from the current count each clock edge rise
generate
    full_adder lsb_timerAdder(
        .Cin(0),
        .A(out[0]),
        .B(adderEN), //enable acts as a carry in to add
        .Y(adderY[0]),
        .Cout(carryWire[0])
    );
    for(i = 1; i < 6; i = i + 1) //total of 6 adders made
    begin
        full_adder timerAdder(
        .Cin(carryWire[i - 1]),
        .A(out[i]),
        .B(adderEN),
        .Y(adderY[i]),
        .Cout(carryWire[i])
    );
    end
endgenerate

assign state = out;

endmodule