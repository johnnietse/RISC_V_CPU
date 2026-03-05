// ============================================================================
// Module:      clock_divider
// Description: Parameterizable clock divider. Default: 50 MHz → 250 Hz.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module clock_divider #(
    parameter DIV_COUNT = 32'd100000
)(
    input  wire clk,
    input  wire rst_n,
    output reg  clk_out
);

reg [31:0] count;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        clk_out <= 1'b0;
        count   <= 32'd0;
    end else begin
        count <= count + 32'd1;
        if (count == DIV_COUNT) begin
            count   <= 32'd0;
            clk_out <= ~clk_out;
        end
    end
end

endmodule
