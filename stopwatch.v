//StopWatch: Modulo-60 Counter
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state     //6-bits to represent the highest number 59
);

wire [5:0] out; //Q output carry wire
wire [5:0] adderY; //adder output sum wire
wire [5:0] carryWire; //adder carry wire
wire modReset; //Carries the modulo reset signal which triggers at 59

//count/load mux that sits in front of the D input
wire [5:0] dInput;
assign dInput = modReset ? 6'b000000 : adderY; //Switch between 0 and the adderY for each D input if modReset is tripped.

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

generate
    full_adder lsb_stopAdder(
        .Cin(0),
        .A(out[0]),
        .B(en), //enable acts as a carry in to add. If zero, every other DFF and adder holds current values
        .Y(adderY[0]),
        .Cout(carryWire[0])
    );
    for(i = 1; i < 6; i = i + 1) //total of 6 adders made
    begin
        full_adder stopAdder(
        .Cin(carryWire[i - 1]),
        .A(out[i]),
        .B(0), //zero after the first, adding not subtracting
        .Y(adderY[i]),
        .Cout(carryWire[i])
    );
    end
endgenerate

//Modulo check for reset
assign modReset = out[0] & out[1] & out[3] & out[4] & out[5]; //Reset signal sent at 59th tick
assign state = out;
   
endmodule