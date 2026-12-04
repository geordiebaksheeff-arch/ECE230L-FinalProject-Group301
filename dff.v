module dff(
    //input Default, //Not needed remanate I think 
    input D,
    input clk,
    input reset,
    output reg Q
);

    initial begin
        Q <= 0;
    end

    always @(posedge clk, posedge reset) begin
        if (reset)
            Q <= 0;
        else
            Q <= D;
    end

endmodule