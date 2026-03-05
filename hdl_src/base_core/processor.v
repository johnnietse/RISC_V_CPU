// ============================================================================
// Module:      processor
// Description: Top-level processor connecting control unit and datapath.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`include "constants.vh"

module processor (
    input  wire        clk,
    input  wire        rst_n,
    output wire [31:0] mem_addr,
    output wire [31:0] mem_data_out,
    input  wire [31:0] mem_data_in,
    input  wire        mem_ready,
    output wire        mem_read,
    output wire        mem_write,
    input  wire [31:0] port_in,
    output wire [31:0] port_out
);

wire pc_rst_n, pc_en, pc_ret_addr_en, pc_load, pc_offset;
wire rf_write, wb_reg_en;
wire [3:0] rf_read_addr_a, rf_read_addr_b, rf_write_addr;
wire [3:0] alu_op;
wire alu_zero, alu_negative;
wire reg_a_en, reg_b_en, result_hi_en, result_lo_en, result_store_en;
wire br_is_zero, br_is_nonzero, br_is_positive, br_is_negative;
wire port_out_en;
wire [31:0] port_out_data;
wire sel_alu_b_imm, sel_result_hi, sel_wb_mem;
wire sel_mem_addr_pc, sel_alu_stored, sel_wb_pc, sel_wb_port;
wire [31:0] immediate;
wire pipe_rst_n;

control_unit u_control (
    .clk(clk), .rst_n(rst_n), .mem_ready(mem_ready),
    .mem_data_in(mem_data_in), .mem_read(mem_read), .mem_write(mem_write),
    .pipe_rst_n(pipe_rst_n), .pc_rst_n(pc_rst_n), .pc_en(pc_en),
    .pc_ret_addr_en(pc_ret_addr_en), .pc_load(pc_load), .pc_offset(pc_offset),
    .rf_write(rf_write), .rf_read_addr_a(rf_read_addr_a),
    .rf_read_addr_b(rf_read_addr_b), .rf_write_addr(rf_write_addr),
    .wb_reg_en(wb_reg_en), .alu_op(alu_op),
    .reg_a_en(reg_a_en), .reg_b_en(reg_b_en),
    .result_hi_en(result_hi_en), .result_lo_en(result_lo_en),
    .result_store_en(result_store_en),
    .br_is_zero(br_is_zero), .br_is_nonzero(br_is_nonzero),
    .br_is_positive(br_is_positive), .br_is_negative(br_is_negative),
    .port_out_en(port_out_en),
    .sel_alu_b_imm(sel_alu_b_imm), .sel_result_hi(sel_result_hi),
    .sel_wb_mem(sel_wb_mem), .sel_mem_addr_pc(sel_mem_addr_pc),
    .sel_alu_stored(sel_alu_stored), .sel_wb_pc(sel_wb_pc),
    .sel_wb_port(sel_wb_port), .immediate(immediate)
);

datapath u_datapath (
    .clk(clk), .rst_n(pipe_rst_n),
    .mem_data_in(mem_data_in), .mem_addr(mem_addr), .mem_data_out(mem_data_out),
    .port_in(port_in), .port_out(port_out_data),
    .pc_rst_n(pc_rst_n), .pc_en(pc_en), .pc_ret_addr_en(pc_ret_addr_en),
    .pc_load(pc_load), .pc_offset(pc_offset),
    .rf_write(rf_write), .rf_read_addr_a(rf_read_addr_a),
    .rf_read_addr_b(rf_read_addr_b), .rf_write_addr(rf_write_addr),
    .wb_reg_en(wb_reg_en), .alu_op(alu_op),
    .reg_a_en(reg_a_en), .reg_b_en(reg_b_en),
    .result_hi_en(result_hi_en), .result_lo_en(result_lo_en),
    .result_store_en(result_store_en),
    .br_is_zero(br_is_zero), .br_is_nonzero(br_is_nonzero),
    .br_is_positive(br_is_positive), .br_is_negative(br_is_negative),
    .alu_negative(alu_negative), .alu_zero(alu_zero),
    .sel_alu_b_imm(sel_alu_b_imm), .sel_result_hi(sel_result_hi),
    .sel_wb_mem(sel_wb_mem), .sel_mem_addr_pc(sel_mem_addr_pc),
    .sel_alu_stored(sel_alu_stored), .sel_wb_pc(sel_wb_pc),
    .sel_wb_port(sel_wb_port), .immediate(immediate)
);

reg32 u_port_out_reg (
    .clk(clk), .rst_n(rst_n), .en(port_out_en),
    .data_in(port_out_data), .data_out(port_out)
);

endmodule
