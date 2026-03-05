// ============================================================================
// Module:      control_unit
// Description: Multi-cycle control unit for the MiniSRC processor. Generates
//              all datapath control signals based on current instruction
//              and execution cycle. 5-cycle state machine:
//                Cycle 1: Fetch | Cycle 2: Decode | Cycle 3: Execute
//                Cycle 4: Memory | Cycle 5: Write-Back
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`include "isa_defs.vh"
`include "alu_ops.vh"

module control_unit (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        mem_ready,
    input  wire [31:0] mem_data_in,
    output wire        mem_read,
    output wire        mem_write,
    output wire        pipe_rst_n,
    output wire        pc_rst_n,
    output wire        pc_en,
    output wire        pc_ret_addr_en,
    output wire        pc_load,
    output wire        pc_offset,
    output wire        rf_write,
    output wire [3:0]  rf_read_addr_a,
    output wire [3:0]  rf_read_addr_b,
    output wire [3:0]  rf_write_addr,
    output wire        wb_reg_en,
    output wire [3:0]  alu_op,
    output wire        reg_a_en,
    output wire        reg_b_en,
    output wire        result_hi_en,
    output wire        result_lo_en,
    output wire        result_store_en,
    input  wire        br_is_zero,
    input  wire        br_is_nonzero,
    input  wire        br_is_positive,
    input  wire        br_is_negative,
    output wire        port_out_en,
    output wire        sel_alu_b_imm,
    output wire        sel_result_hi,
    output wire        sel_wb_mem,
    output wire        sel_mem_addr_pc,
    output wire        sel_alu_stored,
    output wire        sel_wb_pc,
    output wire        sel_wb_port,
    output wire [31:0] immediate
);

// ---- Cycle Counter --------------------------------------------------------
reg [5:1] cycle;
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        cycle <= 5'b00001;
    else if (mem_ready & ~is_halt)
        cycle <= {cycle[4:1], cycle[5]};
end

// ---- Instruction Register -------------------------------------------------
wire [31:0] ir_value;
reg32 u_ir (
    .clk(clk), .rst_n(rst_n), .en(cycle[1]),
    .data_in(mem_data_in), .data_out(ir_value)
);

// ---- Instruction Decoder --------------------------------------------------
wire [3:0]  dec_reg_a, dec_reg_b, dec_reg_c;
wire [4:0]  dec_opcode;
wire [31:0] dec_immediate, dec_branch_offset;
wire [1:0]  dec_branch_cond;

instruction_decoder u_decoder (
    .instruction(ir_value), .opcode(dec_opcode),
    .reg_a(dec_reg_a), .reg_b(dec_reg_b), .reg_c(dec_reg_c),
    .immediate(dec_immediate), .branch_offset(dec_branch_offset),
    .branch_condition(dec_branch_cond)
);

// ---- Opcode Decode --------------------------------------------------------
wire is_add  = (dec_opcode == `OP_ADD);
wire is_sub  = (dec_opcode == `OP_SUB);
wire is_and  = (dec_opcode == `OP_AND);
wire is_or   = (dec_opcode == `OP_OR);
wire is_ror  = (dec_opcode == `OP_ROR);
wire is_rol  = (dec_opcode == `OP_ROL);
wire is_srl  = (dec_opcode == `OP_SRL);
wire is_sra  = (dec_opcode == `OP_SRA);
wire is_sll  = (dec_opcode == `OP_SLL);
wire is_r_format = is_add | is_sub | is_and | is_or | is_ror | is_rol | is_srl | is_sra | is_sll;

wire is_ld   = (dec_opcode == `OP_LD);
wire is_ldi  = (dec_opcode == `OP_LDI);
wire is_st   = (dec_opcode == `OP_ST);
wire is_addi = (dec_opcode == `OP_ADDI) || is_ldi;
wire is_andi = (dec_opcode == `OP_ANDI);
wire is_ori  = (dec_opcode == `OP_ORI);
wire is_div  = (dec_opcode == `OP_DIV);
wire is_mul  = (dec_opcode == `OP_MUL);
wire is_neg  = (dec_opcode == `OP_NEG);
wire is_not  = (dec_opcode == `OP_NOT);
wire is_i_format = is_ld | is_st | is_addi | is_andi | is_ori | is_div | is_mul | is_neg | is_not;

wire is_branch   = (dec_opcode == `OP_BR);
wire is_b_format = is_branch;

wire is_jal  = (dec_opcode == `OP_JAL);
wire is_jr   = (dec_opcode == `OP_JR);
wire is_in   = (dec_opcode == `OP_IN);
wire is_out  = (dec_opcode == `OP_OUT);
wire is_mflo = (dec_opcode == `OP_MFLO);
wire is_mfhi = (dec_opcode == `OP_MFHI);
wire is_j_format = is_jal | is_jr | is_mflo | is_mfhi | is_in | is_out;

wire is_nop  = (dec_opcode == `OP_NOP);
wire is_halt = (dec_opcode == `OP_HLT);

// ---- Branch Evaluation ----------------------------------------------------
wire br_cond_met = (dec_branch_cond == `BR_COND_ZERO && br_is_zero)     |
                   (dec_branch_cond == `BR_COND_NZRO && br_is_nonzero)  |
                   (dec_branch_cond == `BR_COND_POS  && br_is_positive) |
                   (dec_branch_cond == `BR_COND_NEG  && br_is_negative);
wire branch_taken = br_cond_met && is_branch;

// ---- Control Signal Generation --------------------------------------------
assign pipe_rst_n = rst_n;
assign pc_rst_n   = rst_n;

assign pc_en          = cycle[1] || (cycle[3] && (branch_taken || is_jal || is_jr));
assign pc_ret_addr_en = cycle[1];
assign pc_offset      = cycle[3] && branch_taken;
assign pc_load        = cycle[3] && (is_jr || is_jal);

assign rf_read_addr_a = (is_r_format | is_i_format) ? dec_reg_b :
                        (is_j_format)               ? dec_reg_a : 4'h0;
assign rf_read_addr_b = (is_i_format | is_b_format | is_j_format) ? dec_reg_a :
                        (is_r_format)                              ? dec_reg_c : 4'h0;
assign rf_write_addr  = is_jal ? 4'd8 : dec_reg_a;

assign rf_write = cycle[5] && (is_r_format ||
                               (is_i_format && !is_div && !is_mul && !is_st) ||
                               is_mfhi || is_mflo || is_jal || is_in);
assign wb_reg_en = 1'b1;

assign alu_op = (is_add || is_addi)  ? `ALU_OP_ADD :
                (is_sub)             ? `ALU_OP_SUB :
                (is_or  || is_ori)   ? `ALU_OP_OR  :
                (is_and || is_andi)  ? `ALU_OP_AND :
                (is_mul)             ? `ALU_OP_MUL :
                (is_div)             ? `ALU_OP_DIV :
                (is_sll)             ? `ALU_OP_SLL :
                (is_srl)             ? `ALU_OP_SRL :
                (is_sra)             ? `ALU_OP_SRA :
                (is_ror)             ? `ALU_OP_ROR :
                (is_rol)             ? `ALU_OP_ROL :
                (is_not)             ? `ALU_OP_NOT :
                (is_neg)             ? `ALU_OP_NEG :
                `ALU_OP_ADD;

assign reg_a_en        = 1'b1;
assign reg_b_en        = 1'b1;
assign result_hi_en    = 1'b1;
assign result_lo_en    = 1'b1;
assign result_store_en = is_div || is_mul;

assign port_out_en     = is_out && cycle[4];

assign sel_alu_b_imm   = is_i_format && !(is_div || is_mul);
assign sel_result_hi   = is_mfhi;
assign sel_wb_mem      = is_ld;
assign sel_mem_addr_pc = !((is_ld || is_st) && cycle[4]);
assign sel_alu_stored  = is_mflo || is_mfhi;
assign sel_wb_pc       = is_jal;
assign sel_wb_port     = is_in;

assign immediate = is_branch ? dec_branch_offset : dec_immediate;
assign mem_read  = cycle[1] || (cycle[4] && is_ld);
assign mem_write = cycle[4] && is_st;

endmodule
