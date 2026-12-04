//File taken from a previous lab we did. basically the eaxmple we were given in the final project doc. - GB
module dff(
    //input Default, //Not needed remanate I think - GB
    input D,
    input clk,
    input reset,
    output reg Q
);

    initial begin
        Q <= 1'b0;
    end

    always @(posedge clk, posedge reset) begin
        if (reset)
            Q <= 1'b0;
        else
            Q <= D;
    end

endmodule