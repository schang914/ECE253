`timescale 1ns / 1ns

module control_path(
    input  logic Clock,
    input  logic Reset,
    input  logic Go,
    output logic load,
    output logic shift_op,
    output logic ResultValid
);

    // FSM states:
    typedef enum logic [2:0] {
        S_IDLE  = 3'd0,
        S_STEP1 = 3'd1,
        S_STEP2 = 3'd2,
        S_STEP3 = 3'd3,
        S_STEP4 = 3'd4,
        S_DONE  = 3'd5
    } statetype;

    statetype current_state, next_state;

    // Next-state logic
    always_comb begin
        case (current_state)
            S_IDLE:  next_state = Go ? S_STEP1 : S_IDLE;
            S_STEP1: next_state = S_STEP2;
            S_STEP2: next_state = S_STEP3;
            S_STEP3: next_state = S_STEP4;
            S_STEP4: next_state = S_DONE;
            S_DONE:  next_state = Go ? S_STEP1 : S_DONE;
            default: next_state = S_IDLE;
        endcase
    end

    // Output logic
    always_comb begin
        load        = 1'b0;
        shift_op    = 1'b0;
        ResultValid = 1'b0;

        case (current_state)
            S_IDLE: begin
                if (Go)
                    load = 1'b1; // Load inputs into registers in 1 clock cycle
            end
            S_STEP1, S_STEP2, S_STEP3, S_STEP4: begin
                shift_op = 1'b1; // Perform 1 bit iteration per cycle
            end
            S_DONE: begin
                ResultValid = 1'b1; // Remain high until new Go is asserted
                if (Go)
                    load = 1'b1;
            end
            default: ;
        endcase
    end

    // State registers (synchronous active-high reset)
    always_ff @(posedge Clock) begin
        if (Reset)
            current_state <= S_IDLE;
        else
            current_state <= next_state;
    end

endmodule

module datapath(
    input  logic       Clock,
    input  logic       Reset,
    input  logic       load,
    input  logic       shift_op,
    input  logic [3:0] Divisor,
    input  logic [3:0] Dividend,
    output logic [3:0] Quotient,
    output logic [3:0] Remainder
);

    logic [4:0] A; 
    logic [3:0] Q; 
    logic [4:0] M; 

    logic [4:0] A_shifted;
    logic [4:0] ALU_sub;

    assign A_shifted = {A[3:0], Q[3]};
    assign ALU_sub = A_shifted - M;

    always_ff @(posedge Clock) begin
        if (Reset) begin
            A <= 5'd0;
            Q <= 4'd0;
            M <= 5'd0;
        end else if (load) begin
            A <= 5'd0;
            Q <= Dividend;
            M <= {1'b0, Divisor};
        end else if (shift_op) begin
            if (ALU_sub[4]) begin
                A <= A_shifted;
                Q <= {Q[2:0], 1'b0};
            end else begin
                A <= ALU_sub;
                Q <= {Q[2:0], 1'b1};
            end
        end
    end

    assign Quotient  = Q;
    assign Remainder = A[3:0];

endmodule

module part3(
    input  logic       Clock,
    input  logic       Reset,
    input  logic       Go,
    input  logic [3:0] Divisor,
    input  logic [3:0] Dividend,
    output logic [3:0] Quotient,
    output logic [3:0] Remainder,
    output logic       ResultValid
);

    // Internal control signals
    logic load;
    logic shift_op;
    control_path control(
        .Clock(Clock),
        .Reset(Reset),
        .Go(Go),
        .load(load),
        .shift_op(shift_op),
        .ResultValid(ResultValid)
    );
    datapath data(
        .Clock(Clock),
        .Reset(Reset),
        .load(load),
        .shift_op(shift_op),
        .Divisor(Divisor),
        .Dividend(Dividend),
        .Quotient(Quotient),
        .Remainder(Remainder)
    );

endmodule