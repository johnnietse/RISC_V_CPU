// ============================================================================
// Module:      barrel_shifter
// Description: 32-bit barrel shifter supporting left shift, logical right
//              shift, and arithmetic right shift via sub-modules.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module barrel_shifter (
    input  wire [31:0] data_in,
    input  wire [4:0]  shift_amount,
    input  wire        is_logic,   // 1 = logical shift, 0 = arithmetic shift
    input  wire        is_right,   // 1 = right shift,   0 = left shift
    output wire [31:0] data_out
);

wire [31:0] left_result, right_arith_result, right_logic_result, right_result;

shift_left u_shift_left (
    .data_in     (data_in),
    .shift_amount(shift_amount),
    .data_out    (left_result)
);

shift_right_arith u_shift_right_arith (
    .data_in     (data_in),
    .shift_amount(shift_amount),
    .data_out    (right_arith_result)
);

shift_right_logic u_shift_right_logic (
    .data_in     (data_in),
    .shift_amount(shift_amount),
    .data_out    (right_logic_result)
);

assign right_result = is_logic ? right_logic_result : right_arith_result;
assign data_out     = is_right ? right_result       : left_result;

endmodule


// ============================================================================
// Module:      shift_left
// Description: 32-bit logical left shift using 5-stage barrel shifter
// ============================================================================

module shift_left (
    input  wire [31:0] data_in,
    input  wire [4:0]  shift_amount,
    output wire [31:0] data_out
);

wire [31:0] s1, s2, s3, s4, s5;

assign s1 = shift_amount[0] ? {data_in[30:0],  1'd0}  : data_in;
assign s2 = shift_amount[1] ? {s1[29:0],       2'd0}  : s1;
assign s3 = shift_amount[2] ? {s2[27:0],       4'd0}  : s2;
assign s4 = shift_amount[3] ? {s3[23:0],       8'd0}  : s3;
assign s5 = shift_amount[4] ? {s4[15:0],       16'd0} : s4;

assign data_out = s5;

endmodule


// ============================================================================
// Module:      shift_right_arith
// Description: 32-bit arithmetic right shift (sign-extending) barrel shifter
// ============================================================================

module shift_right_arith (
    input  wire [31:0] data_in,
    input  wire [4:0]  shift_amount,
    output wire [31:0] data_out
);

wire [31:0] s1, s2, s3, s4, s5;

assign s1 = shift_amount[0] ? {{1{data_in[31]}},  data_in[31:1]}  : data_in;
assign s2 = shift_amount[1] ? {{2{s1[31]}},       s1[31:2]}       : s1;
assign s3 = shift_amount[2] ? {{4{s2[31]}},       s2[31:4]}       : s2;
assign s4 = shift_amount[3] ? {{8{s3[31]}},       s3[31:8]}       : s3;
assign s5 = shift_amount[4] ? {{16{s4[31]}},      s4[31:16]}      : s4;

assign data_out = s5;

endmodule


// ============================================================================
// Module:      shift_right_logic
// Description: 32-bit logical right shift (zero-filling) barrel shifter
// ============================================================================

module shift_right_logic (
    input  wire [31:0] data_in,
    input  wire [4:0]  shift_amount,
    output wire [31:0] data_out
);

wire [31:0] s1, s2, s3, s4, s5;

assign s1 = shift_amount[0] ? {1'd0,  data_in[31:1]}  : data_in;
assign s2 = shift_amount[1] ? {2'd0,  s1[31:2]}       : s1;
assign s3 = shift_amount[2] ? {4'd0,  s2[31:4]}       : s2;
assign s4 = shift_amount[3] ? {8'd0,  s3[31:8]}       : s3;
assign s5 = shift_amount[4] ? {16'd0, s4[31:16]}      : s4;

assign data_out = s5;

endmodule