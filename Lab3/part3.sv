module part3(input logic Clock, Reset_b,
            input logic [3:0] Data, 
            input logic [2:0] Function,
            output logic [7:0] ALU_reg_out);
    
    logic [3:0] A, B;
    logic [7:0] ALU_result;

    //Signal A is the external Data input
    //Signal B is the lower 4 bits of the register output

    //Connecting the external input and register feedback into the ALU
    assign A = Data;
    assign B = ALU_reg_out [3:0];

    //Combinational ALU that calculates the next result
    always_comb
    begin
        case (Function)
            3'd0: ALU_result = A + B;       // function 0
            3'd1: ALU_result = A * B;       // function 1
            3'd2: ALU_result = B << A;      // function 2, left shift B by A bits
            3'd3: ALU_result = 8'b00000000; // function 3
        endcase
    end
    
    //8-Bit Register that stores the result on the rising clock edge
    always_ff @(posedge Clock)
    begin
        if (Reset_b) begin
            ALU_reg_out <= 8'b00000000; // reset to 0 when Reset_b = 1
        end else begin
            ALU_reg_out <= ALU_result;  // storing ALU output
        end
    end
endmodule
