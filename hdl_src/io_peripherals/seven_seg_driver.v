// ============================================================================
// Module:      seven_seg_driver
// Description: 32-bit hex display driver — 8 seven-segment displays
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module seven_seg_driver (
    input  wire [31:0] value,
    output wire [6:0]  seg0, seg1, seg2, seg3,
    output wire [6:0]  seg4, seg5, seg6, seg7
);

hex_to_seven_seg d0 (.hex_digit(value[3:0]),   .segments(seg0));
hex_to_seven_seg d1 (.hex_digit(value[7:4]),   .segments(seg1));
hex_to_seven_seg d2 (.hex_digit(value[11:8]),  .segments(seg2));
hex_to_seven_seg d3 (.hex_digit(value[15:12]), .segments(seg3));
hex_to_seven_seg d4 (.hex_digit(value[19:16]), .segments(seg4));
hex_to_seven_seg d5 (.hex_digit(value[23:20]), .segments(seg5));
hex_to_seven_seg d6 (.hex_digit(value[27:24]), .segments(seg6));
hex_to_seven_seg d7 (.hex_digit(value[31:28]), .segments(seg7));

endmodule
