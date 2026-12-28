module full_adder(input logic a, b, c_i,
                output logic s, c_o);
    logic a_xor_b;

    assign a_xor_b = (a ^ b);
    assign s = (c_i ^ a_xor_b);
    assign c_o = (a & b) | (b & c_i) | (a & c_i);
endmodule

module part1(input logic [3:0] a, b, 
            input logic c_in, 
            output logic [3:0] s, c_out);

    full_adder w1 (.a(a[0]), .b(b[0]), .c_i(c_in), .s(s[0]), .c_o(c_out[0]));
    full_adder w2 (.a(a[1]), .b(b[1]), .c_i(c_out[0]), .s(s[1]), .c_o(c_out[1]));
    full_adder w3 (.a(a[2]), .b(b[2]), .c_i(c_out[1]), .s(s[2]), .c_o(c_out[2]));
    full_adder w4 (.a(a[3]), .b(b[3]), .c_i(c_out[2]), .s(s[3]), .c_o(c_out[3]));
endmodule