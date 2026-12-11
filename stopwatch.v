//StopWatch: Modulo-60 Counter
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state,     //6-bits to represent the highest number 59
    output [5:0] minState //minute state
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
assign modReset = en & (out == 6'd59); //Reset signal sent at 59th tick
assign state = out;


//minute
wire [5:0] minDInput; //min D input
wire [5:0] minOut; //min DFF output
wire [5:0] minAdderY; //min adder Y output
wire [5:0] minCarryOut; //min adder carry

wire minModReset; //resets at 59 minutes and if en and modReset are true
assign minModReset = en & (minOut == 6'd59) & modReset;

assign minDInput = minModReset ? 6'b000000 : minAdderY; //Switch between 0 and the adderY for each D input if modReset is tripped.

generate

    dff minStopLSB_Dff(
    .D(minDInput[0]),
    .clk(clk),
    .reset(rst),
    .Q(minOut[0])
    );
    for(i = 1; i < 6; i = i + 1) //total of 6 dff made
    begin
        dff minStopDff(
        .D(minDInput[i]),
        .clk(clk),
        .reset(rst),
        .Q(minOut[i])
        );
    end
endgenerate

//adders for counter

generate
    full_adder lsb_minStopAdder(
        .Cin(0),
        .A(minOut[0]),
        .B(modReset), //enable acts as a carry in to add. If zero, every other DFF and adder holds current values
        .Y(minAdderY[0]),
        .Cout(minCarryOut[0])
    );
    for(i = 1; i < 6; i = i + 1) //total of 6 adders made
    begin
        full_adder minStopAdder(
        .Cin(minCarryOut[i - 1]),
        .A(minOut[i]),
        .B(0), //zero after the first, adding not subtracting
        .Y(minAdderY[i]),
        .Cout(minCarryOut[i])
    );
    end
endgenerate

assign minState = minOut;
   
endmodule