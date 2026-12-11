module top 
(
    input clk,           // 100 MHz
    input btnC,          // reset
    input [15:0] sw,     // switches
    output [15:0] led,    //LEDs
    output [3:0] an,     //Outputs for 7-segment display
    output [6:0] seg     //Outputs for 7-segment display
);

/******** DO NOT MODIFY ********/
wire clk_1Hz;       //Generate Internal 1Hz Clock
wire btnC_1Hz;     //Stretch load signal

//If running simulation, output clock frequency is 100MHz, else 1Hz
`ifndef SYNTHESIS
    assign clk_1Hz = clk;
`else
    clk_div #(.INPUT_FREQ(100_000_000), .OUTPUT_FREQ(1)) clk_div_1Hz 
    (.iclk(clk) , .rst(btnC) , .oclk(clk_1Hz));
`endif

// Check stopwatch/timer frequency
initial begin
`ifndef SYNTHESIS
    $display("Stopwatch/Timer Frequency set to 100MHz");
`else
    $display("Stopwatch/Timer Frequency set to 1Hz");
`endif
end

//Seven Segment Display Interface
seven_segment_inf seven_segment_inf_inst (.clk(clk), .rst(btnC), .count(count) , .min_count(minCount), .anode(an), .segs(seg));
/********************************/

/******** UNCOMMENT & UPDATE THIS SECTION ********/
//wire "count" feeds in count value to seven segment display. This should be a 6-bit value
//This will decide if seven segment display shows stopwatch count or timer count
wire [5:0] count = mux_Display;
wire [5:0] minCount = min_Mux_Display;

/******** UPDATE THIS SECTION ********/
/******* INITIALIZE STOPWATCH AND TIMER MODULE ***********/
// Control signals
wire mode   = sw[0];        // 0 = stopwatch, 1= timer
wire run    = sw[1];        // 0 = pause (circuit holds it state), 1 = run (counter increments/decrements)
wire load   = sw[2];        // 1 = load value from load_value into timer counter, 0 = do nothing
wire [5:0] load_value = sw[15:10];      //Set Timer Value (Value to load in timer)

wire [5:0] min_load_value = sw[9:4]; //minute load value
wire [5:0] minStopwatchState;
wire [5:0] minTimerState;

wire en_Stopwatch = ~mode & run;    //Set enable signal for stopwatch
wire en_timer = mode & run;     //Set enable signal for timer
wire [5:0] stopwatch_State;
assign led[8:3] = stopwatch_State; //leds for current stopwatch state
wire [5:0] timer_State;
assign led[15:10] = timer_State; //leds for current timer state

//A multiplex for if the display should use the timer or stopwatch values
wire [5:0] mux_Display;
assign mux_Display[5:0] = mode ? timer_State[5:0] : stopwatch_State[5:0];

wire [5:0] min_Mux_Display;
assign min_Mux_Display[5:0] = mode ? minTimerState[5:0] : minStopwatchState[5:0];

//Stopwatch Module Instance
//Use "clk_1Hz" as clock signal to stopwatch and timer modules
stopwatch StopWatch(
    .clk(clk_1Hz),
    .rst(btnC),
    .en(en_Stopwatch),
    .state(stopwatch_State[5:0]),
    .minState(minStopwatchState[5:0])
);

//Timer Module Instance
//Use "clk_1Hz" as clock signal to stopwatch and timer modules
timer timer(
    .clk(clk_1Hz),
    .rst(btnC),
    .en(en_timer),
    .load(load), //Just load? -GB
    .load_value(load_value[5:0]),
    .minLoadValue(min_load_value[5:0]),
    .state(timer_State[5:0]),
    .minState(minTimerState[5:0])
);


/* TODO LIST - GB
A proper readme detailing the project. Nothing special.
Optional:
Implement a minute modulo for timer and stopwatch. Add them to the 7 seg dis
Hour implementation? Maybe make it a real clock? Seconds would need to be kicked off the display for this mode
*/


endmodule