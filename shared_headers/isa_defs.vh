// ============================================================================
// File:        isa_defs.vh
// Description: MiniSRC Instruction Set Architecture — opcode and branch
//              condition encodings (5-bit opcodes, 2-bit branch codes)
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`ifndef _ISA_DEFS_VH_
`define _ISA_DEFS_VH_

// ---------------------------------------------------------------------------
// R-Format Instructions (3 register operands)
// ---------------------------------------------------------------------------
`define OP_ADD  5'b00011
`define OP_SUB  5'b00100
`define OP_AND  5'b00101
`define OP_OR   5'b00110
`define OP_ROR  5'b00111
`define OP_ROL  5'b01000
`define OP_SRL  5'b01001
`define OP_SRA  5'b01010
`define OP_SLL  5'b01011

// ---------------------------------------------------------------------------
// I-Format Instructions (2 register operands + 19-bit immediate)
// ---------------------------------------------------------------------------
`define OP_LD   5'b00000
`define OP_LDI  5'b00001
`define OP_ST   5'b00010
`define OP_ADDI 5'b01100
`define OP_ANDI 5'b01101
`define OP_ORI  5'b01110
`define OP_DIV  5'b01111
`define OP_MUL  5'b10000
`define OP_NEG  5'b10001
`define OP_NOT  5'b10010

// ---------------------------------------------------------------------------
// B-Format Instructions (branch with condition code)
// ---------------------------------------------------------------------------
`define OP_BR   5'b10011

// ---------------------------------------------------------------------------
// J-Format Instructions (1 register operand)
// ---------------------------------------------------------------------------
`define OP_JAL  5'b10100
`define OP_JR   5'b10101
`define OP_IN   5'b10110
`define OP_OUT  5'b10111
`define OP_MFLO 5'b11000
`define OP_MFHI 5'b11001

// ---------------------------------------------------------------------------
// M-Format Instructions (no operands)
// ---------------------------------------------------------------------------
`define OP_NOP  5'b11010
`define OP_HLT  5'b11011

// ---------------------------------------------------------------------------
// Branch Condition Codes (2-bit, encoded in instruction bits [20:19])
// ---------------------------------------------------------------------------
`define BR_COND_ZERO 2'b00
`define BR_COND_NZRO 2'b01
`define BR_COND_POS  2'b10
`define BR_COND_NEG  2'b11

`endif
