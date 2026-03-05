`timescale 1ns/1ps
`include "isa_defs.vh"
`include "constants.vh"
`include "encoding_macros.vh"
// ============================================================================
// Module:      tb_processor (simulation testbench)
// Description: Top-level testbench exercising basic instruction flow.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module tb_processor ();

parameter START_ADDR = `RESET_VECTOR;
`define NUM_INSTRUCTIONS 5

wire clk;
reg  rst_n = 1'b0;

clock_generator u_clk_gen (.rst_n(rst_n), .clk_out(clk));

wire        mem_read, mem_write;
wire [31:0] proc_mem_data_out, proc_mem_addr;
reg  [31:0] proc_mem_data_in;
reg  [31:0] i_mem [0:`NUM_INSTRUCTIONS];
reg  [31:0] d_mem [0:255];

processor u_proc (
    .clk(clk), .rst_n(rst_n),
    .mem_addr(proc_mem_addr), .mem_data_out(proc_mem_data_out),
    .mem_data_in(proc_mem_data_in), .mem_ready(1'b1),
    .mem_read(mem_read), .mem_write(mem_write)
);

initial begin
    d_mem[0] = 32'd3;
    d_mem[1] = 32'd5;
    i_mem[0] = `ENCODE_I(`OP_LD,  4'd1, 4'd0, 19'd20);
    i_mem[1] = `ENCODE_J(`OP_JAL, 4'd1);
    i_mem[2] = `ENCODE_I(`OP_LD,  4'd1, 4'd0, 19'd21);
    i_mem[3] = `ENCODE_R(`OP_ADD, 4'd3, 4'd1, 4'd2);
    i_mem[4] = `ENCODE_J(`OP_JR,  4'hF);
    #1;
    rst_n = 1'b1;
end

always @(mem_read or mem_write) begin
    if (mem_read) begin
        if (proc_mem_addr < 32'd20)
            proc_mem_data_in = i_mem[proc_mem_addr - START_ADDR];
        else
            proc_mem_data_in = d_mem[proc_mem_addr - 32'd20];
    end else begin
        proc_mem_data_in = `ENCODE_M(`OP_NOP);
    end
    if (mem_write) begin
        d_mem[proc_mem_addr] = proc_mem_data_out;
        $display("MEM WRITE: addr=%0d data=%0d", proc_mem_addr, proc_mem_data_out);
    end
end

endmodule
