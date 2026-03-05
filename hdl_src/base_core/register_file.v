// ============================================================================
// Module:      register_file
// Description: 16-entry x 32-bit register file with 2 read ports and 1 write
//              port. Register 0 is hardwired to zero.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module register_file (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        write_en,
    input  wire [3:0]  read_addr_a,
    input  wire [3:0]  read_addr_b,
    input  wire [3:0]  write_addr,
    output wire [31:0] read_data_a,
    output wire [31:0] read_data_b,
    input  wire [31:0] write_data
);

wire r1_wr,  r2_wr,  r3_wr,  r4_wr,  r5_wr,  r6_wr,  r7_wr,  r8_wr,
     r9_wr,  r10_wr, r11_wr, r12_wr, r13_wr, r14_wr, r15_wr;

wire [31:0] r1_q,  r2_q,  r3_q,  r4_q,  r5_q,  r6_q,  r7_q,  r8_q,
            r9_q,  r10_q, r11_q, r12_q, r13_q, r14_q, r15_q;

assign r1_wr  = (write_addr == 4'd1)  && write_en;
assign r2_wr  = (write_addr == 4'd2)  && write_en;
assign r3_wr  = (write_addr == 4'd3)  && write_en;
assign r4_wr  = (write_addr == 4'd4)  && write_en;
assign r5_wr  = (write_addr == 4'd5)  && write_en;
assign r6_wr  = (write_addr == 4'd6)  && write_en;
assign r7_wr  = (write_addr == 4'd7)  && write_en;
assign r8_wr  = (write_addr == 4'd8)  && write_en;
assign r9_wr  = (write_addr == 4'd9)  && write_en;
assign r10_wr = (write_addr == 4'd10) && write_en;
assign r11_wr = (write_addr == 4'd11) && write_en;
assign r12_wr = (write_addr == 4'd12) && write_en;
assign r13_wr = (write_addr == 4'd13) && write_en;
assign r14_wr = (write_addr == 4'd14) && write_en;
assign r15_wr = (write_addr == 4'd15) && write_en;

assign read_data_a = (read_addr_a == 4'd1)  ? r1_q  : (read_addr_a == 4'd2)  ? r2_q  :
                     (read_addr_a == 4'd3)  ? r3_q  : (read_addr_a == 4'd4)  ? r4_q  :
                     (read_addr_a == 4'd5)  ? r5_q  : (read_addr_a == 4'd6)  ? r6_q  :
                     (read_addr_a == 4'd7)  ? r7_q  : (read_addr_a == 4'd8)  ? r8_q  :
                     (read_addr_a == 4'd9)  ? r9_q  : (read_addr_a == 4'd10) ? r10_q :
                     (read_addr_a == 4'd11) ? r11_q : (read_addr_a == 4'd12) ? r12_q :
                     (read_addr_a == 4'd13) ? r13_q : (read_addr_a == 4'd14) ? r14_q :
                     (read_addr_a == 4'd15) ? r15_q : 32'd0;

assign read_data_b = (read_addr_b == 4'd1)  ? r1_q  : (read_addr_b == 4'd2)  ? r2_q  :
                     (read_addr_b == 4'd3)  ? r3_q  : (read_addr_b == 4'd4)  ? r4_q  :
                     (read_addr_b == 4'd5)  ? r5_q  : (read_addr_b == 4'd6)  ? r6_q  :
                     (read_addr_b == 4'd7)  ? r7_q  : (read_addr_b == 4'd8)  ? r8_q  :
                     (read_addr_b == 4'd9)  ? r9_q  : (read_addr_b == 4'd10) ? r10_q :
                     (read_addr_b == 4'd11) ? r11_q : (read_addr_b == 4'd12) ? r12_q :
                     (read_addr_b == 4'd13) ? r13_q : (read_addr_b == 4'd14) ? r14_q :
                     (read_addr_b == 4'd15) ? r15_q : 32'd0;

reg32 r1  (.clk(clk), .rst_n(rst_n), .en(r1_wr),  .data_in(write_data), .data_out(r1_q));
reg32 r2  (.clk(clk), .rst_n(rst_n), .en(r2_wr),  .data_in(write_data), .data_out(r2_q));
reg32 r3  (.clk(clk), .rst_n(rst_n), .en(r3_wr),  .data_in(write_data), .data_out(r3_q));
reg32 r4  (.clk(clk), .rst_n(rst_n), .en(r4_wr),  .data_in(write_data), .data_out(r4_q));
reg32 r5  (.clk(clk), .rst_n(rst_n), .en(r5_wr),  .data_in(write_data), .data_out(r5_q));
reg32 r6  (.clk(clk), .rst_n(rst_n), .en(r6_wr),  .data_in(write_data), .data_out(r6_q));
reg32 r7  (.clk(clk), .rst_n(rst_n), .en(r7_wr),  .data_in(write_data), .data_out(r7_q));
reg32 r8  (.clk(clk), .rst_n(rst_n), .en(r8_wr),  .data_in(write_data), .data_out(r8_q));
reg32 r9  (.clk(clk), .rst_n(rst_n), .en(r9_wr),  .data_in(write_data), .data_out(r9_q));
reg32 r10 (.clk(clk), .rst_n(rst_n), .en(r10_wr), .data_in(write_data), .data_out(r10_q));
reg32 r11 (.clk(clk), .rst_n(rst_n), .en(r11_wr), .data_in(write_data), .data_out(r11_q));
reg32 r12 (.clk(clk), .rst_n(rst_n), .en(r12_wr), .data_in(write_data), .data_out(r12_q));
reg32 r13 (.clk(clk), .rst_n(rst_n), .en(r13_wr), .data_in(write_data), .data_out(r13_q));
reg32 r14 (.clk(clk), .rst_n(rst_n), .en(r14_wr), .data_in(write_data), .data_out(r14_q));
reg32 r15 (.clk(clk), .rst_n(rst_n), .en(r15_wr), .data_in(write_data), .data_out(r15_q));

endmodule
