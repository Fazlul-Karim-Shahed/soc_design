
`include "riscv_defines.vh"
`include "alu_params.svh"

module control_unit(
    input   logic  [6:0]    opcode,
    input   logic  [2:0]    func3,
    input   logic  [6:0]    func7, 
   
    output  logic           reg_write,
    output  logic           mem_write, mem_read,
    output  logic [3:0]     alu_op,
    output  logic           mem_to_reg,
    output  logic           alu_imm,
    output  logic           jump,
    output  logic           branch

);

    always @(*) begin
        
        reg_write   = 'b0;
        mem_write   = 'b0;
        mem_read    = 'b0;
        mem_to_reg  = 'b0;
        alu_imm     = 'b0;
        jump        = 'b0;
        alu_op	    = 'b0;

        case(opcode)
           `OPCODE_ITYPE_ARITH: begin
                reg_write   = 'b1;
                alu_imm     = 'b1;

                case(func3)
                    `FUNCT3_ADDI: alu_op        = `ALU_ADD;
                    `FUNCT3_SLTI: alu_op        = `ALU_SLT;
                    `FUNCT3_SLTIU: alu_op       = `ALU_SLTU;
                    `FUNCT3_XORI: alu_op        = `ALU_XOR;
                    `FUNCT3_ORI: alu_op         = `ALU_OR;
                    `FUNCT3_ANDI: alu_op        = `ALU_AND;
                    `FUNCT3_SLLI: alu_op        = `ALU_SLL;
                    `FUNCT3_SRLI_SRAI: alu_op   = (func7 == `FUNCT7_NORMAL) ? `ALU_SRL : `ALU_SRA;
                endcase
            end

            `OPCODE_RTYPE: begin
                reg_write   = 'b1;
                alu_imm     = 'b0;

                case(func3)
                    `FUNCT3_ADD_SUB: alu_op = (func7 == `FUNCT7_NORMAL) ? `ALU_ADD : `ALU_SUB;
                    `FUNCT3_SLL: alu_op     = `ALU_SLL;
                    `FUNCT3_SLT: alu_op     = `ALU_SLT;
                    `FUNCT3_SLTU: alu_op    = `ALU_SLTU;
                    `FUNCT3_XOR: alu_op     = `ALU_XOR;
                    `FUNCT3_OR: alu_op      = `ALU_OR;
                    `FUNCT3_AND: alu_op     = `ALU_AND;
                    `FUNCT3_SRL_SRA: alu_op = (func7 == `FUNCT7_NORMAL) ? `ALU_SRL : `ALU_SRA;
                endcase
            end
            
            
            `OPCODE_LOAD: begin
                reg_write   = 'b1;
                mem_read    = 'b1;
                alu_imm     = 'b1;
                mem_to_reg  = 'b1;
                
                // Need more
                alu_op      = `ALU_ADD;

            end

            `OPCODE_STORE: begin
                mem_write   = 'b1;
                alu_imm     = 'b1;    
                
                // Need more
                alu_op      = `ALU_ADD;
            end

            `OPCODE_JAL: begin
                jump     = 'b1;
                reg_write= 'b1;
                
                // Need more
                alu_op      = `ALU_ADD;
            end
            
        endcase

    end



endmodule
