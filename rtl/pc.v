module pc #(
    parameter WIDTH=32
)(
    
    input wire clk,
    input wire rst_n,
    input wire [WIDTH-1:0] pc_next,
    output wire [WIDTH-1:0] pc_out

);


    always @(posedge clk or negedge rst_n) begin
        
        if(!rst_n)
            pc_out <= 32'h0;
        else
            pc_out <= pc_next;

    end

endmodule
