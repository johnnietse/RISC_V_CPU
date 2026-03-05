// ============================================================================
// Module:      divider_32bit
// Description: 32-bit combinational non-restoring divider. Accepts only
//              positive (unsigned) inputs; signed handling is done in the ALU.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module divider_32bit (
    input  wire [31:0] dividend,
    input  wire [31:0] divisor,
    output wire [31:0] quotient,
    output wire [31:0] remainder
);

wire [31:0] quot;
wire [31:0] partial_remainder [31:0];

// Initialize the first partial remainder as 0
assign partial_remainder[0] = 32'd0;

// 31 non-restoring division stages
generate
    genvar i;
    for (i = 0; i < 31; i = i + 1) begin : gen_stage
        divider_stage stage (
            .partial_rem_in (partial_remainder[i]),
            .dividend_bit   (dividend[31-i]),
            .divisor        (divisor),
            .partial_rem_out(partial_remainder[i+1]),
            .quotient_bit   (quot[31-i])
        );
    end
endgenerate

// Final division stage (manual — handles last bit and remainder correction)
wire [31:0] final_shift, final_result;

assign final_shift  = {partial_remainder[31][30:0], dividend[0]};
assign final_result = final_shift[31] ? final_shift + divisor : final_shift - divisor;
assign quot[0]      = ~final_result[31];

// Remainder correction: if result is negative, add divisor back
assign remainder = final_result[31] ? final_result + divisor : final_result;
assign quotient  = quot;

endmodule


// ============================================================================
// Module:      divider_stage
// Description: Single stage of the non-restoring division algorithm
// ============================================================================

module divider_stage (
    input  wire [31:0] partial_rem_in,
    input  wire        dividend_bit,
    input  wire [31:0] divisor,
    output wire [31:0] partial_rem_out,
    output wire        quotient_bit
);

wire [31:0] shifted;

// Shift the next dividend bit into the partial remainder
assign shifted = {partial_rem_in[30:0], dividend_bit};

// Non-restoring: add if negative, subtract if positive
assign partial_rem_out = shifted[31] ? shifted + divisor : shifted - divisor;

// Quotient bit is 1 if result is positive (or zero)
assign quotient_bit = ~partial_rem_out[31];

endmodule