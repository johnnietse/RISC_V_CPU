// ============================================================================
// Module:      carry_lookahead_adder
// Description: 32-bit Carry Lookahead Adder built from four 8-bit CLA blocks.
//              Provides sum, carry, overflow, zero, and negative flags.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module carry_lookahead_adder (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire        carry_in,
    output wire [31:0] sum,
    output wire        carry_out,
    output wire        overflow,
    output wire        zero,
    output wire        negative
);

wire [3:0] carry_chain;

assign carry_chain[0] = carry_in;

cla_8bit block0 (
    .a        (a[7:0]),
    .b        (b[7:0]),
    .carry_in (carry_chain[0]),
    .carry_out(carry_chain[1]),
    .sum      (sum[7:0]),
    .overflow ()
);

cla_8bit block1 (
    .a        (a[15:8]),
    .b        (b[15:8]),
    .carry_in (carry_chain[1]),
    .carry_out(carry_chain[2]),
    .sum      (sum[15:8]),
    .overflow ()
);

cla_8bit block2 (
    .a        (a[23:16]),
    .b        (b[23:16]),
    .carry_in (carry_chain[2]),
    .carry_out(carry_chain[3]),
    .sum      (sum[23:16]),
    .overflow ()
);

cla_8bit block3 (
    .a        (a[31:24]),
    .b        (b[31:24]),
    .carry_in (carry_chain[3]),
    .carry_out(carry_out),
    .sum      (sum[31:24]),
    .overflow (overflow)
);

assign zero     = ~|sum;
assign negative = sum[31];

endmodule


// ============================================================================
// Module:      cla_8bit
// Description: 8-bit Carry Lookahead Adder block with generate/propagate logic
// ============================================================================

module cla_8bit (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       carry_in,
    output wire       carry_out,
    output wire [7:0] sum,
    output wire       overflow
);

wire [7:0] gen, prop;    // Generate and Propagate signals
wire [8:0] carry;        // Internal carry chain

// Generate and Propagate
assign gen  = a & b;
assign prop = a | b;

// Carry Lookahead equations
assign carry[0] = carry_in;
assign carry[1] = gen[0] | (prop[0] & carry[0]);
assign carry[2] = gen[1] | (prop[1] & gen[0]) | (&prop[1:0] & carry[0]);
assign carry[3] = gen[2] | (prop[2] & gen[1]) | (&prop[2:1] & gen[0]) | (&prop[2:0] & carry[0]);
assign carry[4] = gen[3] | (prop[3] & gen[2]) | (&prop[3:2] & gen[1]) | (&prop[3:1] & gen[0]) | (&prop[3:0] & carry[0]);
assign carry[5] = gen[4] | (prop[4] & gen[3]) | (&prop[4:3] & gen[2]) | (&prop[4:2] & gen[1]) | (&prop[4:1] & gen[0]) | (&prop[4:0] & carry[0]);
assign carry[6] = gen[5] | (prop[5] & gen[4]) | (&prop[5:4] & gen[3]) | (&prop[5:3] & gen[2]) | (&prop[5:2] & gen[1]) | (&prop[5:1] & gen[0]) | (&prop[5:0] & carry[0]);
assign carry[7] = gen[6] | (prop[6] & gen[5]) | (&prop[6:5] & gen[4]) | (&prop[6:4] & gen[3]) | (&prop[6:3] & gen[2]) | (&prop[6:2] & gen[1]) | (&prop[6:1] & gen[0]) | (&prop[6:0] & carry[0]);
assign carry[8] = gen[7] | (prop[7] & gen[6]) | (&prop[7:6] & gen[5]) | (&prop[7:5] & gen[4]) | (&prop[7:4] & gen[3]) | (&prop[7:3] & gen[2]) | (&prop[7:2] & gen[1]) | (&prop[7:1] & gen[0]) | (&prop[7:0] & carry[0]);

assign carry_out = carry[8];

// Sum
assign sum = a ^ b ^ carry[7:0];

// Overflow: XOR of final two carry bits
assign overflow = carry[7] ^ carry[6];

endmodule
