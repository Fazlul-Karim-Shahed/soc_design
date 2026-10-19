module sign_extender #(
    parameter int IN_WIDTH=12,
    parameter int OUT_WIDTH=32
) (
    input   logic   [IN_WIDTH-1:0]  imm,
    output  logic   [OUT_WIDTH-1:0] imm_ext
);

    assign imm_ext = {{(OUT_WIDTH-IN_WIDTH){imm[IN_WIDTH-1]}}, imm[IN_WIDTH-1:0]};
    
endmodule