// ============================================================================
// Module:      program_counter
// Description: Program Counter with increment, branch offset, and direct
//              load capabilities. Includes a return-address register for JAL.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`include "constants.vh"

module program_counter #(
    parameter START_ADDR = 32'h00000000
)(
    input  wire        clk,
    input  wire        rst_n,
    input  wire        en,
    input  wire        ret_addr_en,
    input  wire        load_en,
    input  wire        offset_en,
    input  wire [31:0] load_addr,
    input  wire [31:0] offset,
    output wire [31:0] pc_out,
    output wire [31:0] ret_addr_out
);

wire [31:0] pc_value, ret_addr_value, adder_input, adder_result, pc_next;

assign adder_input = offset_en ? offset : `PC_STEP;

carry_lookahead_adder u_pc_adder (
    .a(adder_input), .b(pc_value), .carry_in(1'b0),
    .sum(adder_result), .carry_out(), .overflow(), .zero(), .negative()
);

assign pc_next = load_en ? load_addr : adder_result;

reg32 #(.RESET_VAL(START_ADDR)) u_pc (
    .clk(clk), .rst_n(rst_n), .en(en),
    .data_in(pc_next), .data_out(pc_value)
);

reg32 u_ret_addr (
    .clk(clk), .rst_n(rst_n), .en(ret_addr_en),
    .data_in(adder_result), .data_out(ret_addr_value)
);

assign pc_out       = pc_value;
assign ret_addr_out = ret_addr_value;

endmodule
