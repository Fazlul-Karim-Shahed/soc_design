
// Top module

module cpu_top #(
    parameter int WIDTH=32, 
    parameter int DEPTH=256,
    parameter int INSTR_DEPTH=1024
)(

    input   logic clk,
    input   logic rst_n

);

    // Internal Signals
    logic   [WIDTH-1:0] pc_next;
    logic   [WIDTH-1:0] pc_out;
    logic   [WIDTH-1:0] instr;
    logic   [6:0]       opcode;
    logic   [2:0]       func3;
    logic   [6:0]       func7;
    logic   [4:0]       rs2;
    logic   [4:0]       rs1;
    logic   [4:0]       rd;
    logic   [20:0]      imm;
    logic   [WIDTH-1:0] imm_ext;

    logic               reg_write;
    logic               mem_write;
    logic               mem_read;
    logic   [3:0]       alu_op;
    logic               mem_to_reg;
    logic               alu_imm;
    logic               branch;
    logic               jump;
    logic               zero;

    logic   [WIDTH-1:0] reg_rdata1;
    logic   [WIDTH-1:0] reg_rdata2;
    logic   [WIDTH-1:0] mem_rdata;

    logic   [WIDTH-1:0] alu_result;




    // Adder for Program Counter
    assign pc_next = jump ? pc_out + imm_ext : pc_out + 4;
    

    // Program Counter
    pc u_pc(
        .clk(clk),
        .rst_n(rst_n),
        .pc_next(pc_next),
        .pc_out(pc_out)
    );
    

    // Instruction Memory
    instr_mem #(.WIDTH(WIDTH), .INSTR_DEPTH(INSTR_DEPTH)) u_instr_mem (
        .addr(pc_out),
        .instr(instr)
    );
    

    // Decoder
    decoder u_decoder( 
        .instr(instr),
        .opcode(opcode),
        .func3(func3),
        .func7(func7),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .imm(imm)
    );

    sign_extender u_sign_extender(
        .jump(jump),
        .imm(imm),
        .imm_ext(imm_ext)
    );

    // Register file
    reg_file u_reg_file(
	.clk(clk),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .reg_write(reg_write),
        .reg_wdata(mem_to_reg ? mem_rdata : alu_result),
        
	.reg_rdata1(reg_rdata1),
        .reg_rdata2(reg_rdata2)
    );

    // Control Unit
    control_unit u_control_unit(
	.opcode(opcode),
        .func3(func3),
        .func7(func7),
        
        .reg_write(reg_write),
        .mem_write(mem_write), 
        .mem_read(mem_read),
        .alu_op(alu_op),
        .mem_to_reg(mem_to_reg),
        .alu_imm(alu_imm),
        .jump(jump),
        .branch(branch)
    );

    // ALU
    alu u_alu(
        .in1(jump ? pc_out : reg_rdata1),
        .in2(jump ? 'd4 : (alu_imm ? imm_ext : reg_rdata2)),
        .alu_op(alu_op),
        .result(alu_result),
        .zero(zero)
    );

    // Data Memory
    data_mem u_data_mem(
        .clk(clk),
        .mem_addr(alu_result), 
        .mem_wdata(reg_rdata2), 
        .mem_read(mem_read), 
        .mem_write(mem_write),
        .mem_rdata(mem_rdata)
    );


endmodule

