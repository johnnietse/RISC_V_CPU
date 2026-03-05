// ============================================================================
// Module:      alu
// Description: 32-bit Arithmetic Logic Unit supporting add, subtract, AND,
//              OR, XOR, shift, rotate, multiply, divide, NOT, and negate.
//              Produces 64-bit result (hi:lo) for multiply/divide.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`include "alu_ops.vh"

module alu (
    input  wire [31:0] operand_a,
    input  wire [31:0] operand_b,
    input  wire [3:0]  alu_op,
    output wire [31:0] result_hi,
    output wire [31:0] result_lo,
    output wire        zero,
    output wire        negative
);

wire [31:0] lo, hi;

// ---- Adder / Subtractor / Negate ------------------------------------------
wire [31:0] adder_a, adder_b, adder_result;
wire        adder_carry_in, adder_carry_out, adder_overflow;

assign adder_a = (alu_op == `ALU_OP_NEG) ? 32'd0 : operand_a;
assign adder_b = (alu_op == `ALU_OP_SUB) ? (32'hFFFFFFFF ^ operand_b) :
                 (alu_op == `ALU_OP_NEG) ? (32'hFFFFFFFF ^ operand_a) : operand_b;
assign adder_carry_in = (alu_op == `ALU_OP_SUB || alu_op == `ALU_OP_NEG);

carry_lookahead_adder u_adder (
    .a(adder_a), .b(adder_b), .carry_in(adder_carry_in),
    .sum(adder_result), .carry_out(adder_carry_out),
    .overflow(adder_overflow), .zero(), .negative()
);

// ---- Bitwise Logic --------------------------------------------------------
wire [31:0] or_result, xor_result, and_result, not_result;
alu_or  u_or  (.a(operand_a), .b(operand_b), .result(or_result));
alu_xor u_xor (.a(operand_a), .b(operand_b), .result(xor_result));
alu_and u_and (.a(operand_a), .b(operand_b), .result(and_result));
assign not_result = ~operand_a;

// ---- Barrel Shifter -------------------------------------------------------
wire [31:0] shift_result;
barrel_shifter u_shifter (
    .data_in(operand_a), .shift_amount(operand_b[4:0]),
    .is_logic(alu_op != `ALU_OP_SRA), .is_right(alu_op != `ALU_OP_SLL),
    .data_out(shift_result)
);

// ---- Multiplier -----------------------------------------------------------
wire [63:0] mul_product;
wire        mul_negative;
multiplier_32bit u_multiplier (
    .multiplicand(operand_a), .multiplier(operand_b), .product(mul_product)
);
assign mul_negative = mul_product[63];

// ---- Divider (unsigned core, signed handling here) ------------------------
wire        div_a_neg, div_b_neg, div_result_neg;
wire [31:0] div_a_abs, div_b_abs, div_quot_raw, div_rem_raw;
wire [31:0] div_quotient, div_remainder;

assign div_a_neg = operand_a[31];
assign div_b_neg = operand_b[31];
assign div_result_neg = div_a_neg ^ div_b_neg;
assign div_a_abs = div_a_neg ? (32'hFFFFFFFF ^ (operand_a - 1)) : operand_a;
assign div_b_abs = div_b_neg ? (32'hFFFFFFFF ^ (operand_b - 1)) : operand_b;

divider_32bit u_divider (
    .dividend(div_b_abs), .divisor(div_a_abs),
    .quotient(div_quot_raw), .remainder(div_rem_raw)
);
assign div_quotient  = div_result_neg ? (32'hFFFFFFFF ^ div_quot_raw) + 1 : div_quot_raw;
assign div_remainder = div_b_neg      ? (32'hFFFFFFFF ^ div_rem_raw) + 1  : div_rem_raw;

// ---- Rotate ---------------------------------------------------------------
wire [31:0] ror_result, rol_result;
rotate_right u_ror (.data_in(operand_a), .shift_amount(operand_b[4:0]), .data_out(ror_result));
rotate_left  u_rol (.data_in(operand_a), .shift_amount(operand_b[4:0]), .data_out(rol_result));

// ---- Output Muxing --------------------------------------------------------
assign lo = (alu_op == `ALU_OP_ADD) ? adder_result  :
            (alu_op == `ALU_OP_SUB) ? adder_result  :
            (alu_op == `ALU_OP_OR)  ? or_result     :
            (alu_op == `ALU_OP_XOR) ? xor_result    :
            (alu_op == `ALU_OP_AND) ? and_result    :
            (alu_op == `ALU_OP_MUL) ? mul_product[31:0]  :
            (alu_op == `ALU_OP_DIV) ? div_quotient  :
            (alu_op == `ALU_OP_SLL) ? shift_result  :
            (alu_op == `ALU_OP_SRL) ? shift_result  :
            (alu_op == `ALU_OP_SRA) ? shift_result  :
            (alu_op == `ALU_OP_ROR) ? ror_result    :
            (alu_op == `ALU_OP_ROL) ? rol_result    :
            (alu_op == `ALU_OP_NOT) ? not_result    :
            (alu_op == `ALU_OP_NEG) ? adder_result  :
            32'h00000000;

assign hi = (alu_op == `ALU_OP_MUL) ? mul_product[63:32] :
            (alu_op == `ALU_OP_DIV) ? div_remainder       :
            32'h00000000;

assign result_lo = lo;
assign result_hi = hi;

// ---- Status Flags ---------------------------------------------------------
assign negative = (alu_op == `ALU_OP_ADD) ? adder_result[31] :
                  (alu_op == `ALU_OP_SUB) ? adder_result[31] :
                  (alu_op == `ALU_OP_MUL) ? mul_negative     :
                  (alu_op == `ALU_OP_DIV) ? div_result_neg   :
                  lo[31];
assign zero = ({hi, lo} == 64'd0);

endmodule
