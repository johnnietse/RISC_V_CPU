`timescale 1ms/1ps
// ============================================================================
// Module:      clock_generator (simulation only)
// Description: Generates clock for testbenches. Default: 50 MHz.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module clock_generator #(
    parameter CLOCK_FREQ = 50e6
)(
    input  wire rst_n,
    output wire clk_out
);

parameter CLOCK_PERIOD = 1000 / CLOCK_FREQ;

reg clk_reg = 1'b0;
assign clk_out = clk_reg & rst_n;

always begin
    #(CLOCK_PERIOD / 2);
    clk_reg = ~clk_reg & rst_n;
end

endmodule
