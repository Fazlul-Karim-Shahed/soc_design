module data_mem #(
    parameter int WIDTH=32,
    parameter int DEPTH=256
)(

    input   logic               clk,
    input   logic   [WIDTH-1:0] mem_addr, mem_wdata, 
    input   logic               mem_read, mem_write,
    output  logic   [WIDTH-1:0] mem_rdata
);

    reg [WIDTH-1:0] mem [0:DEPTH-1];

    assign mem_rdata = mem_read ? mem[mem_addr[9:2]] : 'b0;

    always @(posedge clk) begin
        if(mem_write)
            mem[mem_addr[9:2]] <= mem_wdata;
    end


endmodule
