// ============================================================================
// Module:      datapath
// Description: Processor datapath: register file, ALU, program counter,
//              pipeline registers, and multiplexers.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`include "constants.vh"

module datapath (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [31:0] mem_data_in,
    output wire [31:0] mem_addr,
    output wire [31:0] mem_data_out,
    input  wire [31:0] port_in,
    output wire [31:0] port_out,
    input  wire        pc_rst_n,
    input  wire        pc_en,
    input  wire        pc_ret_addr_en,
    input  wire        pc_load,
    input  wire        pc_offset,
    input  wire        rf_write,
    input  wire [3:0]  rf_read_addr_a,
    input  wire [3:0]  rf_read_addr_b,
    input  wire [3:0]  rf_write_addr,
    input  wire        wb_reg_en,
    input  wire [3:0]  alu_op,
    input  wire        reg_a_en,
    input  wire        reg_b_en,
    input  wire        result_hi_en,
    input  wire        result_lo_en,
    input  wire        result_store_en,
    output wire        br_is_zero,
    output wire        br_is_nonzero,
    output wire        br_is_positive,
    output wire        br_is_negative,
    output wire        alu_negative,
    output wire        alu_zero,
    input  wire        sel_alu_b_imm,
    input  wire        sel_result_hi,
    input  wire        sel_wb_mem,
    input  wire        sel_mem_addr_pc,
    input  wire        sel_alu_stored,
    input  wire        sel_wb_pc,
    input  wire        sel_wb_port,
    input  wire [31:0] immediate
);

// Gated clock (combines clock with reset)
wire gated_clk;
assign gated_clk = clk & rst_n;

// ---- Program Counter ------------------------------------------------------
wire [31:0] pc_value, pc_ret_addr;
program_counter #(.START_ADDR(`RESET_VECTOR)) u_pc (
    .clk(gated_clk), .rst_n(pc_rst_n), .en(pc_en),
    .ret_addr_en(pc_ret_addr_en), .load_en(pc_load), .offset_en(pc_offset),
    .load_addr(rf_read_a_data), .offset(immediate),
    .pc_out(pc_value), .ret_addr_out(pc_ret_addr)
);

// ---- Register File --------------------------------------------------------
wire [31:0] rf_read_a_data, rf_read_b_data, rf_write_data;
register_file u_regfile (
    .clk(gated_clk), .rst_n(rst_n), .write_en(rf_write),
    .read_addr_a(rf_read_addr_a), .read_addr_b(rf_read_addr_b),
    .write_addr(rf_write_addr),
    .read_data_a(rf_read_a_data), .read_data_b(rf_read_b_data),
    .write_data(rf_write_data)
);

// ---- Branch Conditions (evaluated on RF port B = RA in ISA) ---------------
assign br_is_zero     = (rf_read_b_data == 32'd0);
assign br_is_nonzero  = |rf_read_b_data;
assign br_is_positive = ~rf_read_b_data[31] && br_is_nonzero;
assign br_is_negative = rf_read_b_data[31]  && br_is_nonzero;

// ---- ALU Input Registers --------------------------------------------------
wire [31:0] reg_a_value, reg_b_value;
reg32 u_reg_a (.clk(gated_clk), .rst_n(rst_n), .en(reg_a_en), .data_in(rf_read_a_data), .data_out(reg_a_value));
reg32 u_reg_b (.clk(gated_clk), .rst_n(rst_n), .en(reg_b_en), .data_in(rf_read_b_data), .data_out(reg_b_value));

// ---- ALU ------------------------------------------------------------------
wire [31:0] alu_result_hi, alu_result_lo;
alu u_alu (
    .operand_a(reg_a_value),
    .operand_b(sel_alu_b_imm ? immediate : reg_b_value),
    .alu_op(alu_op),
    .result_hi(alu_result_hi), .result_lo(alu_result_lo),
    .zero(alu_zero), .negative(alu_negative)
);

// ---- Result Registers (current cycle) -------------------------------------
wire [31:0] rz_hi_val, rz_lo_val;
reg32 u_rz_hi (.clk(gated_clk), .rst_n(rst_n), .en(result_hi_en), .data_in(alu_result_hi), .data_out(rz_hi_val));
reg32 u_rz_lo (.clk(gated_clk), .rst_n(rst_n), .en(result_lo_en), .data_in(alu_result_lo), .data_out(rz_lo_val));

// ---- Stored Result Registers (persist for MUL/DIV MFHI/MFLO) -------------
wire [31:0] stored_hi_val, stored_lo_val;
reg32 u_stored_hi (.clk(gated_clk), .rst_n(rst_n), .en(result_store_en), .data_in(alu_result_hi), .data_out(stored_hi_val));
reg32 u_stored_lo (.clk(gated_clk), .rst_n(rst_n), .en(result_store_en), .data_in(alu_result_lo), .data_out(stored_lo_val));

// ---- Result Selection Muxes -----------------------------------------------
wire [31:0] stored_selected = sel_result_hi ? stored_hi_val : stored_lo_val;
wire [31:0] rz_selected     = sel_result_hi ? rz_hi_val     : rz_lo_val;
wire [31:0] final_result    = sel_alu_stored ? stored_selected : rz_selected;

// ---- Memory Interface -----------------------------------------------------
assign mem_addr     = sel_mem_addr_pc ? pc_value : final_result;
assign mem_data_out = reg_b_value;
assign port_out     = reg_b_value;

// ---- Write-Back Mux -------------------------------------------------------
wire [31:0] wb_value = sel_wb_mem  ? mem_data_in  :
                       sel_wb_port ? port_in      :
                       sel_wb_pc   ? pc_ret_addr  : final_result;

reg32 u_wb_reg (
    .clk(clk), .rst_n(rst_n), .en(wb_reg_en),
    .data_in(wb_value), .data_out(rf_write_data)
);

endmodule
