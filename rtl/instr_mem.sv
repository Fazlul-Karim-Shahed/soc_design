module instr_mem#(
    parameter int WIDTH=32, 
    parameter int INSTR_DEPTH=1024
)(
    
    input   logic   [WIDTH-1:0] addr,
    output  logic   [WIDTH-1:0] instr

);

    reg [WIDTH-1:0] mem [0:INSTR_DEPTH-1];

    assign instr = mem[addr[11:2]];


endmodule
