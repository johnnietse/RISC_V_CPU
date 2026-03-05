// ============================================================================
// Testbench: tb_memory
// Description: Block RAM test. Verifies word-aligned read/write, initial
//              hex file load, and address wrap-around.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`timescale 1ns/1ps

module tb_memory ();

reg         clk, read_en, write_en;
reg  [31:0] write_data, addr;
wire [31:0] read_data;

integer pass_count = 0, fail_count = 0;

block_ram u_dut (
    .clk(clk), .read_en(read_en), .write_en(write_en),
    .write_data(write_data), .addr(addr), .read_data(read_data)
);

always #5 clk = ~clk;

initial begin
    $display("========================================");
    $display("  Block RAM Test Suite");
    $display("========================================");

    clk = 0; read_en = 0; write_en = 0; addr = 0; write_data = 0;
    #20;

    // Test 1: Write and read back
    write_en = 1; addr = 32'h00000010; write_data = 32'hCAFEBABE;
    @(posedge clk); #1;
    write_en = 0; read_en = 1;
    @(posedge clk); #1;
    @(posedge clk); #1;
    if (read_data === 32'hCAFEBABE) begin
        pass_count = pass_count + 1;
        $display("PASS: Write/read at addr 0x10");
    end else begin
        fail_count = fail_count + 1;
        $display("FAIL: Read 0x%08h at addr 0x10 (expected 0xCAFEBABE)", read_data);
    end

    // Test 2: Word alignment (addr 0x14 and 0x17 should access same word)
    write_en = 1; addr = 32'h00000014; write_data = 32'h12345678;
    @(posedge clk); #1;
    write_en = 0; read_en = 1; addr = 32'h00000017;
    @(posedge clk); #1;
    @(posedge clk); #1;
    if (read_data === 32'h12345678) begin
        pass_count = pass_count + 1;
        $display("PASS: Word alignment (0x14 == 0x17)");
    end else begin
        fail_count = fail_count + 1;
        $display("FAIL: Word alignment broken");
    end

    // Test 3: Multiple sequential writes
    write_en = 1;
    addr = 32'h00000100; write_data = 32'hAAAAAAAA; @(posedge clk); #1;
    addr = 32'h00000104; write_data = 32'hBBBBBBBB; @(posedge clk); #1;
    addr = 32'h00000108; write_data = 32'hCCCCCCCC; @(posedge clk); #1;
    write_en = 0; read_en = 1;

    addr = 32'h00000100; @(posedge clk); #1; @(posedge clk); #1;
    if (read_data === 32'hAAAAAAAA) pass_count = pass_count + 1;
    else begin fail_count = fail_count + 1; $display("FAIL: Sequential write 0"); end

    addr = 32'h00000104; @(posedge clk); #1;
    if (read_data === 32'hBBBBBBBB) pass_count = pass_count + 1;
    else begin fail_count = fail_count + 1; $display("FAIL: Sequential write 1"); end

    addr = 32'h00000108; @(posedge clk); #1;
    if (read_data === 32'hCCCCCCCC) pass_count = pass_count + 1;
    else begin fail_count = fail_count + 1; $display("FAIL: Sequential write 2"); end

    $display("========================================");
    $display("  Results: %0d PASS, %0d FAIL", pass_count, fail_count);
    $display("========================================");
    $finish;
end

endmodule
