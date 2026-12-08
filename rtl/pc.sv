module pc #(
    parameter int WIDTH=32
)(
    
    input   logic               clk,
    input   logic               rst_n,
    input   logic   [WIDTH-1:0] pc_next,
    output  logic   [WIDTH-1:0] pc_out

);


    always @(posedge clk or negedge rst_n) begin
        
        if(!rst_n)
            pc_out <= 32'h0;
        else
            pc_out <= pc_next;

    end

endmodule
