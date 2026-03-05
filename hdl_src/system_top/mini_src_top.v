// ============================================================================
// Module:      mini_src_top
// Description: Top-level system module for the MiniSRC processor on the
//              Altera DE2 board. Connects processor, memory, I/O, and display.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module mini_src_top (
    input  wire        iCLK_50,
    input  wire        iCLK_27,
    input  wire [17:0] iSW,
    input  wire [3:0]  iKEY,
    output wire [6:0]  oHEX0, oHEX1, oHEX2, oHEX3,
    output wire [6:0]  oHEX4, oHEX5, oHEX6, oHEX7,
    output wire [17:0] oLEDR,
    output wire [7:0]  oLEDG
);

wire        sys_clk, sys_rst_n;
wire [31:0] proc_mem_addr, proc_mem_data_out, proc_mem_data_in;
wire        proc_mem_read, proc_mem_write;
wire [31:0] proc_port_out, proc_port_in;

assign oLEDR = proc_mem_addr[19:2];
assign oLEDG = 8'd0;
assign proc_port_in = {14'd0, iSW};

clock_divider u_clk_div (
    .clk(iCLK_50), .rst_n(sys_rst_n), .clk_out(sys_clk)
);

button_debounce u_rst_debounce (
    .clk(iCLK_50), .rst_n(1'b1), .btn_in(iKEY[0]), .btn_out(sys_rst_n)
);

processor u_processor (
    .clk(sys_clk), .rst_n(sys_rst_n),
    .mem_addr(proc_mem_addr), .mem_data_out(proc_mem_data_out),
    .mem_data_in(proc_mem_data_in), .mem_ready(1'b1),
    .mem_read(proc_mem_read), .mem_write(proc_mem_write),
    .port_in(proc_port_in), .port_out(proc_port_out)
);

memory_management_unit u_mmu (
    .clk(sys_clk), .read_en(proc_mem_read), .write_en(proc_mem_write),
    .write_data(proc_mem_data_out), .addr(proc_mem_addr),
    .read_data(proc_mem_data_in)
);

seven_seg_driver u_hex_display (
    .value(proc_port_out),
    .seg0(oHEX0), .seg1(oHEX1), .seg2(oHEX2), .seg3(oHEX3),
    .seg4(oHEX4), .seg5(oHEX5), .seg6(oHEX6), .seg7(oHEX7)
);

endmodule
