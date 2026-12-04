//StopWatch: Modulo-60 Counter
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state     //6-bits to represent the highest number 59
);

wire [5:0] out;
wire modReset;


//AND

assign modReset = out[0] & out[1] & out[3] & out[4] & out[5]; //Reset signal sent at 59th tick


   
endmodule