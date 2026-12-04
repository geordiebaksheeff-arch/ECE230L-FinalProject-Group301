//Timer: Mod-60 downcounter with synchronous load
module timer(
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state     //6-bits to represent the highest number 59
);

wire [5:0] out;
wire modReset;

//will clean up later
wire [5:0] qWire;
wire [5:0] adderY;
wire [5:0] carryWire;

genvar i;

generate

    dff stopLSB_Dff(
    .D(adderY[0]),
    .clk(clk),
    .reset(rst),
    .Q(qWire[0])
    );
    for(i = 1; i < 6; i = i + 1)
    begin
        dff stopDff(
        .D(adderY[i]),
        .clk(clk),
        .reset(rst),
        .Q(qWire[i])
        );
    end
endgenerate

//adders for counter
generate
    full_adder lsb_stopAdder(
        .Cin(0),
        .A(qWire[0]),
        .B(en),
        .Y(adderY[0]),
        .Cout(carryWire[0])
    );
    for(i = 1; i < 6; i = i + 1)
    begin
        full_adder stopAdder(
        .Cin(carryWire[i - 1]),
        .A(qWire[i]),
        .B(en),
        .Y(adderY[i]),
        .Cout(carryWire[i])
    );
    end
endgenerate

//AND

assign modReset = out[0] & out[1] & out[3] & out[4] & out[5]; //Again should tick on the 59th tick

endmodule