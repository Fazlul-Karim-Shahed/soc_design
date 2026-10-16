module data_mem#(
    patameter WIDTH=32
)(

    input wire              clk,
    input wire              rst_n,
    input wire  [WIDTH-1:0] addr, write_data, 
    input wire              mem_read, mem_write,
    output wire [WIDTH-1:0] read_data
);

    reg [WIDTH-1:0] mem [0:255];

    assign read_data =mem_read & mem[addr[9:2]];

    always @(posedge clk) begin
        if(mem_write)
            mem[addr[9:0]] <= write_data;
    end


endmodule
