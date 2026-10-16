module instr_mem#(
    parameter WIDTH=32
)(
    
    input wire [WIDTH-1:0] addr,
    input wire [WIDTH-1:0] instr

);

    reg [WIDTH-1:0] mem [0:255];

    assign instr = mem[addr[9:2]];





endmodule
