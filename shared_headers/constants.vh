// ============================================================================
// File:        constants.vh
// Description: Global processor constants (reset vector, PC increment)
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`ifndef _CONSTANTS_VH_
`define _CONSTANTS_VH_

// Address loaded into the Program Counter on reset
`define RESET_VECTOR 32'h00000000

// Number of bytes per instruction (must be 4 for 32-bit word alignment)
`define PC_STEP 32'h00000004

`endif
