// ============================================================================
// Module:      multiplier_32bit
// Description: 32-bit signed multiplier using Modified Booth Encoding (radix-4)
//              and a carry-save adder (CSA) tree with 4-to-2 reducers.
//              Produces a 64-bit signed product.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module multiplier_32bit (
    input  signed [31:0] multiplicand,
    input  signed [31:0] multiplier,
    output signed [63:0] product
);

localparam N   = 32;
localparam BTH = (N+1)/2;  // Number of Booth-encoded partial products = 16

// Sign-extended multiplicand and its negation
wire signed [N+1:0] a_ext, neg_a;
wire signed [N+1:0] a_ext_2x, neg_a_2x;
wire        [N+1:0] not_a;
wire [BTH-1:0]      booth_sign;
wire [1:0]           booth_mag [BTH-1:0];
wire [2*BTH-1:0]    flat_booth_mag;

assign a_ext    = {{2{multiplicand[N-1]}}, multiplicand};
assign neg_a    = not_a + 1'b1;
assign a_ext_2x = {multiplicand[N-1], multiplicand, 1'b0};
assign neg_a_2x = {neg_a[N:0], 1'b0};

// Bitwise NOT of extended multiplicand
genvar i;
generate
    for (i = 0; i < N+2; i = i + 1) begin : gen_not_a
        assign not_a[i] = ~a_ext[i];
    end
    for (i = 0; i < BTH; i = i + 1) begin : gen_map_booth
        assign booth_mag[i] = {flat_booth_mag[i+BTH], flat_booth_mag[i]};
    end
endgenerate

// Booth Encoding of the multiplier
booth_encoder_nbit #(N) u_booth_enc (
    .value     (multiplier),
    .sign      (booth_sign),
    .magnitude1(flat_booth_mag[2*BTH-1:BTH]),
    .magnitude0(flat_booth_mag[BTH-1:0])
);

// ---------------------------------------------------------------------------
// Generate partial products from Booth encoding
// ---------------------------------------------------------------------------
wire signed [N+1:0]   partial_product [BTH-1:0];
wire signed [2*N-1:0] shifted_pp      [BTH-1:0];

generate
    for (i = 0; i < BTH; i = i + 1) begin : gen_partial_product
        // Select +/-1x or +/-2x multiplicand based on Booth magnitude and sign
        assign partial_product[i] =
            booth_mag[i][1] ? (booth_sign[i] ? neg_a_2x : a_ext_2x) :
            (booth_mag[i][0] ? (booth_sign[i] ? neg_a   : a_ext)    :
            {(N+2){1'b0}});
    end
    for (i = 0; i < BTH; i = i + 1) begin : gen_shifted_pp
        // Sign-extend and shift each partial product to its correct position
        assign shifted_pp[i] = {{(N-2*i){partial_product[i][N+1]}}, partial_product[i], {(2*i){1'b0}}};
    end
endgenerate

// ---------------------------------------------------------------------------
// Carry-Save Adder Tree (3 layers of 4-to-2 reducers)
// ---------------------------------------------------------------------------

// CSA Layer 1: 16 partial products → 4 reducers → 8 values
wire signed [2*N-1:2] csa1_in  [3:0][3:0];
wire signed [2*N:2]   csa1_out [3:0][1:0];
genvar j;
generate
    for (i = 0; i < 4; i = i + 1) begin : gen_csa1
        for (j = 0; j < 4; j = j + 1) begin : gen_csa1_input
            assign csa1_in[i][j] = shifted_pp[4*i+j][2*N-1:2];
        end
        csa_reducer_4to2_nbit #(2*N-2) u_csa1 (
            .w       (csa1_in[i][3]),
            .x       (csa1_in[i][2]),
            .y       (csa1_in[i][1]),
            .z       (csa1_in[i][0]),
            .carry_in(1'b0),
            .sum1    (csa1_out[i][1][2*N:3]),
            .sum0    (csa1_out[i][0][2*N:2])
        );
        assign csa1_out[i][1][2] = 1'b0;
    end
endgenerate

// CSA Layer 2: 8 values → 2 reducers → 4 values
wire [2*N-1:2] csa2_in  [1:0][3:0];
wire [2*N:2]   csa2_out [1:0][1:0];
generate
    for (i = 0; i < 2; i = i + 1) begin : gen_csa2
        for (j = 0; j < 4; j = j + 1) begin : gen_csa2_input
            assign csa2_in[i][j] = csa1_out[2*i+j/2][j%2][2*N-1:2];
        end
        csa_reducer_4to2_nbit #(2*N-2) u_csa2 (
            .w       (csa2_in[i][3]),
            .x       (csa2_in[i][2]),
            .y       (csa2_in[i][1]),
            .z       (csa2_in[i][0]),
            .carry_in(1'b0),
            .sum1    (csa2_out[i][1][2*N:3]),
            .sum0    (csa2_out[i][0][2*N:2])
        );
        assign csa2_out[i][1][2] = 1'b0;
    end
endgenerate

// CSA Layer 3: 4 values → 1 reducer → 2 values
wire [2*N-1:2] csa3_in  [3:0];
wire [2*N:2]   csa3_out [1:0];
generate
    for (i = 0; i < 4; i = i + 1) begin : gen_csa3
        assign csa3_in[i] = csa2_out[i/2][i%2][2*N-1:2];
    end
endgenerate

csa_reducer_4to2_nbit #(2*N-2) u_csa3 (
    .w       (csa3_in[3]),
    .x       (csa3_in[2]),
    .y       (csa3_in[1]),
    .z       (csa3_in[0]),
    .carry_in(1'b0),
    .sum1    (csa3_out[1][2*N:3]),
    .sum0    (csa3_out[0][2*N:2])
);
assign csa3_out[1][2] = 1'b0;

// ---------------------------------------------------------------------------
// Final Carry-Propagate Addition
// ---------------------------------------------------------------------------
assign product = {csa3_out[1][2*N-1:2] + csa3_out[0][2*N-1:2], partial_product[0][1:0]};

endmodule


// ============================================================================
// Module:      booth_encoder_nbit
// Description: Radix-4 Modified Booth Encoder for N-bit signed multiplier.
//              Produces BTH = ceil((N+1)/2) partial product selectors.
// ============================================================================

module booth_encoder_nbit #(
    parameter N = 32
)(
    input  signed [N-1:0]       value,
    output        [(N+1)/2-1:0] sign,
    output        [(N+1)/2-1:0] magnitude1,
    output        [(N+1)/2-1:0] magnitude0
);

wire [N+1:0] value_ext;
assign value_ext = {value[N-1], value, 1'b0};

genvar i;
generate
    for (i = 1; i+1 <= N+1; i = i + 2) begin : gen_booth
        booth_encoder_2bit u_be2 (
            .triplet   (value_ext[i+1:i-1]),
            .sign      (sign[i/2]),
            .magnitude ({magnitude1[i/2], magnitude0[i/2]})
        );
    end
endgenerate

endmodule


// ============================================================================
// Module:      booth_encoder_2bit
// Description: Single radix-4 Booth encoder — maps a 3-bit window to
//              {sign, magnitude} where magnitude ∈ {0, 1, 2}.
//
//   Triplet | Sign | Magnitude
//   --------|------|----------
//    000    |   0  |   00 (0)
//    001    |   0  |   01 (1)
//    010    |   0  |   01 (1)
//    011    |   0  |   10 (2)
//    100    |   1  |   10 (2)
//    101    |   1  |   01 (1)
//    110    |   1  |   01 (1)
//    111    |   0  |   00 (0)
// ============================================================================

module booth_encoder_2bit (
    input  wire [2:0] triplet,
    output wire       sign,
    output wire [1:0] magnitude
);

assign sign         = triplet[2] & (~triplet[1] | ~triplet[0]);
assign magnitude[0] = triplet[1] ^ triplet[0];
assign magnitude[1] = (triplet[2] && !(triplet[1] || triplet[0])) ||
                      (!triplet[2] && (triplet[1] && triplet[0]));

endmodule


// ============================================================================
// Module:      csa_reducer_4to2_nbit
// Description: N-bit 4-to-2 carry-save reducer built from single-bit cells
// ============================================================================

module csa_reducer_4to2_nbit #(
    parameter N = 32
)(
    input  wire [N-1:0] w, x, y, z,
    input  wire         carry_in,
    output wire [N-1:0] sum1,
    output wire [N:0]   sum0
);

wire carry_chain [N:0];
assign carry_chain[0] = carry_in;

genvar i;
generate
    for (i = 0; i < N; i = i + 1) begin : gen_reducer
        csa_reducer_4to2 u_cell (
            .inputs   ({w[i], x[i], y[i], z[i]}),
            .carry_in (carry_chain[i]),
            .sum      ({sum1[i], sum0[i]}),
            .carry_out(carry_chain[i+1])
        );
    end
endgenerate

assign sum0[N] = carry_chain[N];

endmodule


// ============================================================================
// Module:      csa_reducer_4to2
// Description: Single-bit 4-to-2 carry-save reducer cell.
//              carry_out has the same place value as sum[1].
// ============================================================================

module csa_reducer_4to2 (
    input  wire [3:0] inputs,
    input  wire       carry_in,
    output wire [1:0] sum,
    output wire       carry_out
);

wire w, x, y, z;
assign {w, x, y, z} = inputs;

// Derived using Karnaugh Map optimization
assign sum[1]    = (w & x & y & z) | (carry_in & (w ^ x ^ y ^ z));
assign sum[0]    = carry_in ^ w ^ x ^ y ^ z;
assign carry_out = (w | x | y) & (w | x | z) & (w | y | z) & (x | y | z);

endmodule
