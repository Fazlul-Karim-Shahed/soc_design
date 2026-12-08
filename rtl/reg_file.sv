module reg_file #(

    parameter int WIDTH=32

)(

    input   logic               clk,
    input   logic   [4:0]       rs1, rs2, rd,
    input   logic   [WIDTH-1:0] reg_wdata,
    input   logic               reg_write,
    output  logic   [WIDTH-1:0] reg_rdata1, reg_rdata2

);

    reg [WIDTH-1:0] regs [0:WIDTH-1];

    assign reg_rdata1 = (rs1 == 'b0) ? 'b0 : regs[rs1];
    assign reg_rdata2 = (rs2 == 'b0) ? 'b0 : regs[rs2];

    always @(posedge clk) begin
        
        if(reg_write && rd != 0)
            regs[rd] <= reg_wdata;
    end


endmodule
