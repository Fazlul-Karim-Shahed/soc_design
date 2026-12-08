
`include "alu_params.svh"

module alu #(
    parameter int WIDTH=32
)(
    input   logic   [WIDTH-1:0] in1, in2,
    input   logic   [3:0]       alu_op,
    output  logic   [WIDTH-1:0] result,
    output  logic               zero
);

    always @(*) begin
        case(alu_op)
            `ALU_ADD: result = in1 + in2; 
            `ALU_SLT: result = $signed(in1) < $signed(in2) ? 'b1 : 'b0; 
            `ALU_SLTU: result = in1 < in2 ? 'b1 : 'b0; 
            `ALU_XOR: result = in1 ^ in2; 
            `ALU_AND: result = in1 & in2; 
            `ALU_SUB: result = in1 - in2; 
            `ALU_OR: result = in1 | in2; 
            `ALU_SLL: result = in1 << in2[4:0];
            `ALU_SRL: result = in1 >> in2[4:0];
            `ALU_SRA: result = WIDTH'($signed(in1)) >>> in2[4:0];
        endcase
    end

    assign zero = (result == 'b0);

endmodule
