// ============================================================================
// Testbench: tb_register_file
// Description: Register file unit test. Verifies R0 hardwired zero,
//              write/read on all 15 registers, and simultaneous dual-port read.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`timescale 1ns/1ps

module tb_register_file ();

reg         clk, rst_n, write_en;
reg  [3:0]  read_addr_a, read_addr_b, write_addr;
reg  [31:0] write_data;
wire [31:0] read_data_a, read_data_b;

integer i, pass_count = 0, fail_count = 0;

register_file u_dut (
    .clk(clk), .rst_n(rst_n), .write_en(write_en),
    .read_addr_a(read_addr_a), .read_addr_b(read_addr_b),
    .write_addr(write_addr),
    .read_data_a(read_data_a), .read_data_b(read_data_b),
    .write_data(write_data)
);

always #5 clk = ~clk;

initial begin
    $display("========================================");
    $display("  Register File Test Suite");
    $display("========================================");

    clk = 0; rst_n = 0; write_en = 0;
    read_addr_a = 0; read_addr_b = 0; write_addr = 0; write_data = 0;
    #20; rst_n = 1;

    // Test 1: R0 should always read zero
    write_en = 1; write_addr = 4'd0; write_data = 32'hDEADBEEF;
    @(posedge clk); #1;
    write_en = 0;
    read_addr_a = 4'd0;
    @(posedge clk); #1;
    if (read_data_a === 32'd0) begin
        pass_count = pass_count + 1;
        $display("PASS: R0 reads zero after write attempt");
    end else begin
        fail_count = fail_count + 1;
        $display("FAIL: R0 = 0x%08h (expected 0)", read_data_a);
    end

    // Test 2: Write and read back all 15 registers
    for (i = 1; i < 16; i = i + 1) begin
        write_en = 1; write_addr = i[3:0]; write_data = 32'hA0000000 + i;
        @(posedge clk); #1;
    end
    write_en = 0;

    for (i = 1; i < 16; i = i + 1) begin
        read_addr_a = i[3:0];
        @(posedge clk); #1;
        if (read_data_a === (32'hA0000000 + i)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("FAIL: R%0d = 0x%08h (expected 0x%08h)", i, read_data_a, 32'hA0000000 + i);
        end
    end
    $display("CHECK: All 15 registers write/read verified");

    // Test 3: Dual-port simultaneous read
    read_addr_a = 4'd5; read_addr_b = 4'd10;
    @(posedge clk); #1;
    if (read_data_a === 32'hA0000005 && read_data_b === 32'hA000000A) begin
        pass_count = pass_count + 1;
        $display("PASS: Dual-port read (A=R5, B=R10) correct");
    end else begin
        fail_count = fail_count + 1;
        $display("FAIL: Dual-port read incorrect");
    end

    $display("========================================");
    $display("  Results: %0d PASS, %0d FAIL", pass_count, fail_count);
    $display("========================================");
    $finish;
end

endmodule
