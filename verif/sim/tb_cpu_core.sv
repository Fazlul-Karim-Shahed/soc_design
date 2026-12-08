`timescale 1ns / 1ps
`include "load_task.sv"

module tb_cpu_core;

    localparam WIDTH = 32;
    localparam DEPTH = 256;
    localparam INSTR_DEPTH = 1024;
    localparam CLK_PERIOD = 10; // 100 MHz clock period (10 ns)

    // Signals
    bit     clk;
    logic   rst_n;

    // 
    logic [31:0] instr [0:INSTR_DEPTH-1]; 

    initial forever #(CLK_PERIOD / 2) clk = ~clk;

    // DUT Instantiation
    cpu_top #(
        .WIDTH(WIDTH),
        .DEPTH(DEPTH),
        .INSTR_DEPTH(INSTR_DEPTH)
    ) dut (
        .clk   (clk),
        .rst_n (rst_n)
    );

    initial begin
        load_program_hex("rtl/data/program.hex", instr);

        // Copy from tb array into CPU instruction memory
        $display("Backdoor Instruction Loading...\n");
        for (int i = 0; i < INSTR_DEPTH; i++) begin
            dut.u_instr_mem.mem[i] = instr[i];
            $display("instr[%0d] = 0x%08h", i, dut.u_instr_mem.mem[i]);
        end
        $display("Instruction Load Done!!\n");

    end


    initial begin

        rst_n = 0;
        $display("[%0t ns] Reset asserted!", $time);

        #(CLK_PERIOD * 3); // Delay 3 cycle
        rst_n = 1;
        $display("[%0t ns] Reset de-asserted. CPU running...", $time);
        
        $display("Waiting for all task complete");
        #10000;


        $display("All Done! Calculating...\n");

        $display("Final Registers Data: ");
        for (int i = 0; i < WIDTH; i++) begin
            $display("Regs[%0d] = 0x%08h", i, dut.u_reg_file.regs[i]);
        end

        $display("Final Data Memory: ");
        for (int i = 0; i < DEPTH; i++) begin
            $display("Mem[%0d] = 0x%08h", i*4, dut.u_data_mem.mem[i]);
        end



        $display("\n[%0t ns] Finishing Simulation..", $time);
        $finish;
    end

endmodule
