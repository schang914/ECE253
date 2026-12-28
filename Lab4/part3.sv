module part3
#(parameter CLOCK_FREQUENCY=500)(
    input  logic       ClockIn,
    input  logic       Reset,
    input  logic       Start,
    input  logic [2:0] Letter,
    output logic       DotDashOut,
    output logic       NewBitOut
);

    localparam int COUNT_MAX = (CLOCK_FREQUENCY >= 2) ? (CLOCK_FREQUENCY / 2) : 1;
    localparam int COUNTER_WIDTH = $clog2(COUNT_MAX > 1 ? COUNT_MAX : 2);

    typedef enum logic [1:0] {
        S_IDLE,
        S_DELAY,
        S_FLASH
    } state_t;

    state_t state;
    logic [11:0] morse_pattern;
    logic [11:0] shift_reg;
    logic [COUNTER_WIDTH-1:0] rate_counter;
    logic [3:0]  bit_counter;

    always_comb begin
        case (Letter)
            3'b000: morse_pattern = 12'b101110000000; 
            3'b001: morse_pattern = 12'b111010101000; 
            3'b010: morse_pattern = 12'b101110100000; 
            3'b011: morse_pattern = 12'b101010000000;
            3'b100: morse_pattern = 12'b111000000000;
            3'b101: morse_pattern = 12'b101011100000;
            3'b110: morse_pattern = 12'b101010111000; 
            3'b111: morse_pattern = 12'b101110111000; 
            default: morse_pattern = 12'b000000000000;
        endcase
    end

    always_ff @(posedge ClockIn) begin
        if (Reset) begin
            state        <= S_IDLE;
            shift_reg    <= 12'b0;
            rate_counter <= '0;
            bit_counter  <= 4'd0;
            DotDashOut   <= 1'b0;
            NewBitOut    <= 1'b0;
        end else if (Start) begin
            shift_reg    <= morse_pattern;
            rate_counter <= COUNT_MAX - 1;
            bit_counter  <= 4'd0;
            DotDashOut   <= 1'b0;
            NewBitOut    <= 1'b0;
            state        <= S_DELAY;
        end else begin
            case (state)
                S_IDLE: begin
                    DotDashOut <= 1'b0;
                    NewBitOut  <= 1'b0;
                end

                S_DELAY: begin
                    NewBitOut <= 1'b0;
                    if (rate_counter == 0) begin
                        state        <= S_FLASH;
                        DotDashOut   <= shift_reg[11]; // Output bit 0 
                        NewBitOut    <= 1'b1;          // 1st pulse of NewBitOut
                        rate_counter <= COUNT_MAX - 1;
                        bit_counter  <= 4'd0;
                    end else begin
                        rate_counter <= rate_counter - 1'b1;
                    end
                end

                S_FLASH: begin
                    if (rate_counter == 0) begin
                        if (bit_counter == 4'd11) begin
                            state        <= S_IDLE;
                            DotDashOut   <= 1'b0;
                            NewBitOut    <= 1'b0;
                        end else begin
                            bit_counter  <= bit_counter + 1'b1;
                            DotDashOut   <= shift_reg[10];
                            shift_reg    <= {shift_reg[10:0], 1'b0};
                            NewBitOut    <= 1'b1; // 1-cycle pulse at start of new bit
                            rate_counter <= COUNT_MAX - 1;
                        end
                    end else begin
                        rate_counter <= rate_counter - 1'b1;
                        NewBitOut    <= 1'b0; // De-assert after 1 clock cycle
                    end
                end

                default: state <= S_IDLE;
            endcase
        end
    end
endmodule