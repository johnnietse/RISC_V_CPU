// ============================================================================
// Module:      alu_xor
// Description: 32-bit bitwise XOR using gate-level primitives
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module alu_xor (
    input  wire [31:0] a,
    input  wire [31:0] b,
    output wire [31:0] result
);

generate
    genvar i;
    for (i = 0; i < 32; i = i + 1) begin : gen_xor
        xor (result[i], a[i], b[i]);
    end
endgenerate

endmodule