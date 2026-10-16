module control_unit(
    input wire  [6:0]       opcode,
    input wire  [2:0]       func3,
    input wire  [6:0]       func7, 
   
    output wire             reg_write,
    output wire             mem_write, mem_read,
    output wire [3:0]       alu_op,
    output wire             mem_to_reg,
    output wire             alu_imm,
    output wire             branch

);

    `include riscv_defines.vh
    `include alu_params.svh


    always @(*) begin
        
        reg_write   = 'b1;
        mem_write   = 'b0;
        mem_read    = 'b0;
        mem_to_reg  = 'b0;
        alu_imm     = 'b1;
        
        case(opcode) begin
           `OPCODE_ITYPE_ARITH: begin
                reg_write   = 'b1;
                alu_imm     = 'b1;

                case(func3) begin
                    `FUNCT3_ADDI: alu_op        = `ALU_ADD;
                    `FUNCT3_SLTI: alu_op        = `ALU_SLT;
                    `FUNCT3_SLTIU: alu_op       = `ALU_SLTU;
                    `FUNCT3_XORI: alu_op        = `ALU_XOR;
                    `FUNCT3_ORI: alu_op         = `ALU_OR;
                    `FUNCT3_ANDI: alu_op        = `ALU_AND;
                    `FUNCT3_SLLI: alu_op        = `ALU_SLL;
                    `FUNCT3_SRLI_SRAI: alu_op   = (func7 == `FUNCT7_NORMAL) ? `ALU_SRL : `ALU_SRA;
                end
            end

            `OPCODE_RTYPE: begin
                reg_write   = 'b1;
                alu_imm     = 'b0;

                case(func3) begin
                    `FUNCT3_ADD_SUB: alu_op = (func7 == `FUNCT7_NORMAL) ? `ALU_ADD : `ALU_SUB;
                    `FUNCT3_SLL: alu_op     = `ALU_SLL;
                    `FUNCT3_SLT: alu_op     = `ALU_SLT;
                    `FUNCT3_SLTU: alu_op    = `ALU_SLTU;
                    `FUNCT3_XOR: alu_op     = `ALU_XOR;
                    `FUNCT3_OR: alu_op      = `ALU_OR;
                    `FUNCT3_AND: alu_op     = `ALU_AND;
                    `FUNCT3_SRL_SRA: alu_op = (func7 == `FUNCT7_NORMAL) ? `ALU_SRL : `ALU_SRA;
                end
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
                mem_write   = 'b0;
                alu_imm     = 'b1;    
                
                // Need more
                alu_op      = `ALU_ADD;
            end

        end

    end



endmodule
