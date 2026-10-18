module instr_mem#(
    parameter WIDTH=32, 
    parameter DEPTH=256
)(
    
    input   logic   [WIDTH-1:0] addr,
    output  logic   [WIDTH-1:0] instr

);

    reg [WIDTH-1:0] mem [0:DEPTH-1];

    assign instr = mem[addr[9:2]];


endmodule
