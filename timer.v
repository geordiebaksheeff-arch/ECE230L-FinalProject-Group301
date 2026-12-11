//Timer: Mod-60 downcounter with synchronous load
module timer(
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value

    input [5:0] minLoadValue,

    output [5:0] state,     //6-bits to represent the highest number 59

    output [5:0] minState
);

wire [5:0] out; //Q output wires
wire [5:0] adderY; //adder output sum wire
wire [5:0] carryWire; //adder carry wire

//Following block checks if at zero already and if so disables the adders
wire isZero;
assign isZero = out == 6'd0;
wire adderEN;
assign adderEN = isZero ? 1'b0 : en; //Sets the adders B input to 1 if EN is 1 and the current value store is not zero

//count/load mux that sits in front of the DFF from our lectures.
wire [5:0] interMuxWire;
wire [5:0] dInput;
assign interMuxWire = modReset ? 6'd59 : adderY;
assign dInput = load ? load_value : interMuxWire; //Bypass for loading new values. One bus for all 6 positions

//add a case switch mux here. Load and minReset triggers for the switch. LSB is minReset
//00 = AdderY in. 01 = Load 59? 10 = load values. 11 = load values again.


//Using generate to create adders and DFFs
genvar i;
generate

    dff timerLSB_Dff(
    .D(dInput[0]),
    .clk(clk),
    .reset(rst),
    .Q(out[0])
    );
    for(i = 1; i < 6; i = i + 1) //total of 6 dff made
    begin
        dff timerDff(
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

wire minCheck = (minOut != 6'd0) & en;

assign modReset = minCheck & (out == 6'd0); //Reset signal sent at zero
assign state = out;


//minute
wire [5:0] minDInput;
wire [5:0] minOut;
wire [5:0] minAdderY;
wire [5:0] minCarryOut;

wire minIsZero;
assign minIsZero = minOut == 6'd0;
wire interMinEn = modReset & minIsZero;

wire minAdderEn;
assign minAdderEn = interMinEn ? 1'b0 : en; //checks if zero and enables subtraction if not true and en signal is recived.

//DFF with an AND between minIsZero and it's q not equal to 1. If true this is the last minute and the seconds should be reset, else don't reset.

assign minDInput = load ? minLoadValue : minAdderY; //Switch between 0 and the minAdderY for each D input if modReset is tripped.


generate

    dff minTimerLSB_Dff(
    .D(minDInput[0]),
    .clk(clk),
    .reset(rst),
    .Q(minOut[0])
    );
    for(i = 1; i < 6; i = i + 1) //total of 6 dff made
    begin
        dff minTimerDff(
        .D(minDInput[i]),
        .clk(clk),
        .reset(rst),
        .Q(minOut[i])
        );
    end
endgenerate

//adders for counter

generate
    full_adder lsb_minTimerAdder(
        .Cin(0),
        .A(minOut[0]),
        .B(minAdderEn), //enable acts as a carry in to add
        .Y(minAdderY[0]),
        .Cout(minCarryOut[0])
    );
    for(i = 1; i < 6; i = i + 1) //total of 6 adders made
    begin
        full_adder minTimerAdder(
        .Cin(minCarryOut[i - 1]),
        .A(minOut[i]),
        .B(minAdderEn),
        .Y(minAdderY[i]),
        .Cout(minCarryOut[i])
    );
    end
endgenerate

assign minState = minOut;
   

endmodule