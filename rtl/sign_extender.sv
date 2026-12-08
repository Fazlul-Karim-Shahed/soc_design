module sign_extender #(
    parameter int IN_WIDTH=21,
    parameter int OUT_WIDTH=32
) (
    input   logic                   jump,
    input   logic   [IN_WIDTH-1:0]  imm,
    output  logic   [OUT_WIDTH-1:0] imm_ext
);

    assign imm_ext = jump ? {{(OUT_WIDTH - IN_WIDTH){imm[IN_WIDTH-1]}}, imm[IN_WIDTH-1:0]} : {{(20){imm[11]}}, imm[11:0]};
    
endmodule