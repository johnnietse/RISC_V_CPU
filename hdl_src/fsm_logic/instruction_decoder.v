// ============================================================================
// Module:      instruction_decoder
// Description: Decodes a 32-bit MiniSRC instruction into its constituent
//              fields: opcode, register addresses, immediate value,
//              branch offset, and branch condition code.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module instruction_decoder (
    input  wire [31:0] instruction,
    output wire [4:0]  opcode,
    output wire [3:0]  reg_a,
    output wire [3:0]  reg_b,
    output wire [3:0]  reg_c,
    output wire [31:0] immediate,
    output wire [31:0] branch_offset,
    output wire [1:0]  branch_condition
);

assign opcode           = instruction[31:27];
assign reg_a            = instruction[26:23];
assign reg_b            = instruction[22:19];
assign reg_c            = instruction[18:15];
assign immediate        = {{13{instruction[18]}}, instruction[18:0]};
assign branch_offset    = {{11{instruction[18]}}, instruction[18:0], 2'b00};
assign branch_condition = instruction[20:19];

endmodule
