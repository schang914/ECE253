module D_flip_flop(
    input  logic clk,
    input  logic reset_b,
    input  logic d,
    output logic q
);

    always_ff @(posedge clk)
    begin
        if (reset_b) q <= 1'b0;
        else q <= d;
    end
endmodule

module sub_circuit (
    input  logic clock,
    input  logic reset,
    input  logic D,
    input  logic loadn,
    input  logic LoadLeft,
    input  logic left,
    input  logic right,
    output logic Q
);

    logic mux1_out;
    logic mux2_out;

    // First MUX: Selects between left and right neighbor
    // LoadLeft = 1 -> selects 'left' (input 1)
    // LoadLeft = 0 -> selects 'right' (input 0)
    assign mux1_out = LoadLeft ? left : right;

    // Second MUX: Selects between Parallel Load and Shift
    // loadn = 0 -> selects 'D' (input 0)
    // loadn = 1 -> selects 'mux1_out' (input 1)
    assign mux2_out = loadn ? mux1_out : D;

    // Instantiation of D Flip-Flop
    D_flip_flop dff (
        .clk     (clock),
        .reset_b (reset),
        .d       (mux2_out),
        .q       (Q)
    );
endmodule

module part1 (
    input  logic       clock,
    input  logic       reset,
    input  logic       ParallelLoadn,
    input  logic       RotateRight,
    input  logic       ASRight,
    input  logic [3:0] Data_IN,
    output logic [3:0] Q
);

    // ASR_MUX: Selects sign extension (Q[3]) or wrap-around (Q[0])
    // ASRight = 1 -> arithmetic shift right (input 1 = Q[3])
    // ASRight = 0 -> normal rotate right    (input 0 = Q[0])
    logic ASR_mux_out;
    assign ASR_mux_out = ASRight ? Q[3] : Q[0];

    sub_circuit FF1 (
        .clock    (clock),
        .reset    (reset),
        .D        (Data_IN[3]),
        .loadn    (ParallelLoadn),
        .LoadLeft (RotateRight),
        .left     (ASR_mux_out),  // From ASR_MUX
        .right    (Q[2]),        // Right neighbor is Q[2]
        .Q        (Q[3])
    );

    sub_circuit FF2 (
        .clock    (clock),
        .reset    (reset),
        .D        (Data_IN[2]),
        .loadn    (ParallelLoadn),
        .LoadLeft (RotateRight),
        .left     (Q[3]),        // Left neighbor is Q[3]
        .right    (Q[1]),        // Right neighbor is Q[1]
        .Q        (Q[2])
    );

    sub_circuit FF3 (
        .clock    (clock),
        .reset    (reset),
        .D        (Data_IN[1]),
        .loadn    (ParallelLoadn),
        .LoadLeft (RotateRight),
        .left     (Q[2]),        // Left neighbor is Q[2]
        .right    (Q[0]),        // Right neighbor is Q[0]
        .Q        (Q[1])
    );

    sub_circuit FF4 (
        .clock    (clock),
        .reset    (reset),
        .D        (Data_IN[0]),
        .loadn    (ParallelLoadn),
        .LoadLeft (RotateRight),
        .left     (Q[1]),        // Left neighbor is Q[1]
        .right    (Q[3]),        // Wraps around from Q[3]
        .Q        (Q[0])
    );
endmodule