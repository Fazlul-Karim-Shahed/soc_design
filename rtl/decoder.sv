module decoder #(parameter int WIDTH = 32) (
    
    input   logic    [WIDTH-1:0]    instr,
    output  logic    [6:0]          opcode,
    output  logic    [2:0]          func3,
    output  logic    [6:0]          func7,
    output  logic    [4:0]          rs2,
    output  logic    [4:0]          rs1,
    output  logic    [4:0]          rd,
    output  logic    [20:0]         imm

);

    assign opcode = instr[6:0];
    assign rd = instr[11:7];
    assign func3 = instr[14:12];
    assign rs1 = instr[19:15];
    assign rs2 = instr[24:20];
    assign func7 = instr[31:25];

    always @(*) begin
        case (opcode)
            `OPCODE_STORE:       imm = {instr[31:25], instr[11:7]};
            `OPCODE_BRANCH:      imm = {instr[31], instr[7], instr[30:25], instr[11:8]};
            `OPCODE_JAL:         imm = {instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
            `OPCODE_RTYPE:       imm = 'b0;
            default:             imm = instr[31:20];
        endcase
    end



endmodule
