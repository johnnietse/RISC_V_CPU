// ============================================================================
// File:        encoding_macros.vh
// Description: Simulation-only instruction encoding macros for testbenches.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`ifndef _ENCODING_MACROS_VH_
`define _ENCODING_MACROS_VH_

`define ENCODE_R(code, ra, rb, rc) {code, ra, rb, rc, 15'd0}
`define ENCODE_I(code, ra, rb, c) {code, ra, rb, c}
`define ENCODE_B(code, ra, c2, c) {code, ra, 2'b00, c2, c}
`define ENCODE_J(code, ra) {code, ra, 23'd0}
`define ENCODE_M(code) {code, 27'd0}

`endif
