// ============================================================================
// Module:      button_debounce
// Description: Button debouncer using saturating counter. Asserts high
//              after 255 consecutive cycles of input high.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module button_debounce (
    input  wire clk,
    input  wire rst_n,
    input  wire btn_in,
    output reg  btn_out
);

reg [7:0] count;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        count   <= 8'h00;
        btn_out <= 1'b0;
    end else if (btn_in) begin
        if (count != 8'hFF)
            count <= count + 8'h01;
        else
            btn_out <= 1'b1;
    end else begin
        count   <= 8'h00;
        btn_out <= 1'b0;
    end
end

endmodule
