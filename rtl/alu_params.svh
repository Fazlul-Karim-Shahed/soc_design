// alu_params.svh
// ALU Operation Codes


// I TYPE
localparam  [4:0]   ALU_ADD     = 4'd0,
                    ALU_SLT     = 4'd1;
                    ALU_SLTU    = 4'd2;
                    ALU_XOR     = 4'd3;
                    ALU_OR      = 4'd4;
                    ALU_AND     = 4'd5;
                    ALU_SLL     = 4'd6;
                    ALU_SRL     = 4'd7;
                    ALU_SRA     = 4'd8;
                    

// R TYPE
localparam [4:0]    ALU_SUB      = 4'd9,
