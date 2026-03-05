// ============================================================================
// Module:      rotate_left / rotate_right
// Description: 32-bit rotate operations using 5-stage barrel structure
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module rotate_left (
    input  wire [31:0] data_in,
    input  wire [4:0]  shift_amount,
    output wire [31:0] data_out
);

wire [31:0] s1, s2, s3, s4, s5;

assign s1 = shift_amount[0] ? {data_in[30:0], data_in[31]}    : data_in;
assign s2 = shift_amount[1] ? {s1[29:0],      s1[31:30]}      : s1;
assign s3 = shift_amount[2] ? {s2[27:0],      s2[31:28]}      : s2;
assign s4 = shift_amount[3] ? {s3[23:0],      s3[31:24]}      : s3;
assign s5 = shift_amount[4] ? {s4[15:0],      s4[31:16]}      : s4;

assign data_out = s5;

endmodule


module rotate_right (
    input  wire [31:0] data_in,
    input  wire [4:0]  shift_amount,
    output wire [31:0] data_out
);

wire [31:0] s1, s2, s3, s4, s5;

assign s1 = shift_amount[0] ? {data_in[0],  data_in[31:1]}  : data_in;
assign s2 = shift_amount[1] ? {s1[1:0],     s1[31:2]}       : s1;
assign s3 = shift_amount[2] ? {s2[3:0],     s2[31:4]}       : s2;
assign s4 = shift_amount[3] ? {s3[7:0],     s3[31:8]}       : s3;
assign s5 = shift_amount[4] ? {s4[15:0],    s4[31:16]}      : s4;

assign data_out = s5;

endmodule
