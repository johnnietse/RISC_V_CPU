// ============================================================================
// File:        alu_ops.vh
// Description: ALU operation select codes (4-bit control signal encoding)
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`ifndef _ALU_OPS_VH_
`define _ALU_OPS_VH_

`define ALU_OP_ADD 4'h0
`define ALU_OP_SUB 4'h1
`define ALU_OP_OR  4'h2
`define ALU_OP_XOR 4'h3
`define ALU_OP_AND 4'h4
`define ALU_OP_MUL 4'h5
`define ALU_OP_DIV 4'h6
`define ALU_OP_SLL 4'h7
`define ALU_OP_SRL 4'h8
`define ALU_OP_SRA 4'h9
`define ALU_OP_ROR 4'hA
`define ALU_OP_ROL 4'hB
`define ALU_OP_NOT 4'hC
`define ALU_OP_NEG 4'hD

`endif
