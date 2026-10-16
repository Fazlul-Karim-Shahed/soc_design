module alu #(
    parameter WIDTH=32
)(
    input wire  [WIDTH-1:0] in1, in2,
    input wire              alu_op,
    output wire [WIDTH-1:0] result,
    output wire             zero
);

    always @(*) begin
        case(alu_op) begin
            `ALU_ADD: result = in1 + in2; 
            `ALU_SLT: result = $signed(in1) < $signed(in2) ? 'b1 : 'b0; 
            `ALU_SLTU: result = in1 < in2 ? 'b1 : 'b0; 
            `ALU_XOR: result = in1 ^ in2; 
            `ALU_AND: result = in1 & in2; 
            `ALU_SUB: result = in1 - in2; 
            `ALU_OR: result = in1 | in2; 
            `ALU_SLL: result = in1 << in2[4:0]; 
        end
    end

    assign zero = (result == 32'0);

endmodule
