module reg_file#(

    parameter WIDTH=32

)(

    input wire              clk,
    input wire  [4:0]       rs1, rs2, rd,
    input wire  [WIDTH-1:0] write_data,
    input wire              reg_write,
    output wire [WIDTH-1:0] read_data1, read_data2

);

    reg [31:0] regs [0:31];

    assign read_data1 = regs[rs1];
    assign read_data2 = regs[rs2];

    always @(posedge clk) begin
        
        if(reg_write && rd != 0)
            regs[rd] <= write_data;
    
    end

    


endmodule
