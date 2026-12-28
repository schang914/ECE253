module RateDivider
#(parameter CLOCK_FREQUENCY=50000000) (
    input logic ClockIn,
    input logic Reset,
    input logic [1:0] Speed,
    output logic Enable
    );

    logic [$clog2(4*CLOCK_FREQUENCY+1)-1:0] Countrate;
    logic [$clog2(4*CLOCK_FREQUENCY+1)-1:0] Counter;


    always_comb begin
        case(Speed)

            2'b00: Countrate = 1;
            2'b01: Countrate = CLOCK_FREQUENCY;
            2'b10: Countrate = 2*CLOCK_FREQUENCY;
            2'b11: Countrate = 4*CLOCK_FREQUENCY;
            default: Countrate = 1;

        endcase
    end

    assign Enable = (Counter == '0);


    always_ff @(posedge ClockIn) begin
        if (Reset)

            Counter <= '0;
        
        else if (Counter == '0)

            Counter <= Countrate - 1'b1;

        else
            Counter <= Counter - 1'b1;
            
        end

endmodule

module DisplayCounter (
    input logic Clock,
    input logic Reset,
    input logic EnableDC,
    output logic [3:0] CounterValue
);

    always_ff @(posedge Clock) begin
        if (Reset)
            CounterValue <= '0;
        else if (EnableDC)
            CounterValue <= CounterValue + 1'b1;

    end

endmodule

module part2 #(parameter CLOCK_FREQUENCY=50000000) (
    input logic ClockIn, Reset,
    input logic [1:0] Speed,
    output logic [3:0] CounterValue
    );

    logic en;
    RateDivider #(CLOCK_FREQUENCY) rd (.ClockIn(ClockIn), .Reset(Reset), .Speed(Speed), .Enable(en));
    DisplayCounter dc (.Clock(ClockIn), .Reset(Reset), .EnableDC(en), .CounterValue(CounterValue));

endmodule