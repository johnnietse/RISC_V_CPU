// ============================================================================
// Module:      reg32
// Description: 32-bit register with synchronous enable and asynchronous reset
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module reg32 #(
    parameter RESET_VAL = 32'd0
)(
    input  wire        clk,
    input  wire        rst_n,
    input  wire        en,
    input  wire [31:0] data_in,
    output reg  [31:0] data_out
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        data_out <= RESET_VAL;
    else if (en)
        data_out <= data_in;
end

endmodule
