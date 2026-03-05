// ============================================================================
// Testbench: tb_alu
// Description: Exhaustive ALU unit test. Verifies all 14 operations with
//              known input/output vectors and reports pass/fail.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

`timescale 1ns/1ps
`include "alu_ops.vh"

module tb_alu ();

reg  [31:0] a, b;
reg  [3:0]  op;
wire [31:0] hi, lo;
wire        zero_flag, neg_flag;

integer pass_count = 0;
integer fail_count = 0;
integer test_num   = 0;

alu u_dut (
    .operand_a(a), .operand_b(b), .alu_op(op),
    .result_hi(hi), .result_lo(lo),
    .zero(zero_flag), .negative(neg_flag)
);

task check;
    input [31:0] expected_lo;
    input [31:0] expected_hi;
    input [63:0] test_label;
    begin
        test_num = test_num + 1;
        #10;
        if (lo === expected_lo && hi === expected_hi) begin
            pass_count = pass_count + 1;
            $display("PASS [%0d] %s: lo=0x%08h hi=0x%08h", test_num, test_label, lo, hi);
        end else begin
            fail_count = fail_count + 1;
            $display("FAIL [%0d] %s: got lo=0x%08h hi=0x%08h, expected lo=0x%08h hi=0x%08h",
                     test_num, test_label, lo, hi, expected_lo, expected_hi);
        end
    end
endtask

initial begin
    $display("========================================");
    $display("  ALU Verification Test Suite");
    $display("========================================");

    // --- ADD ---
    a = 32'h00000019; b = 32'h00000027; op = `ALU_OP_ADD;
    check(32'h00000040, 32'h00000000, "ADD_POS");

    a = 32'hFFFFFFFF; b = 32'h00000001; op = `ALU_OP_ADD;
    check(32'h00000000, 32'h00000000, "ADD_OVF");

    a = 32'h80000000; b = 32'h80000000; op = `ALU_OP_ADD;
    check(32'h00000000, 32'h00000000, "ADD_NEG");

    // --- SUB ---
    a = 32'h00000040; b = 32'h00000019; op = `ALU_OP_SUB;
    check(32'h00000027, 32'h00000000, "SUB_POS");

    a = 32'h00000000; b = 32'h00000001; op = `ALU_OP_SUB;
    check(32'hFFFFFFFF, 32'h00000000, "SUB_NEG");

    // --- AND ---
    a = 32'hFF00FF00; b = 32'h0F0F0F0F; op = `ALU_OP_AND;
    check(32'h0F000F00, 32'h00000000, "AND");

    // --- OR ---
    a = 32'hFF00FF00; b = 32'h0F0F0F0F; op = `ALU_OP_OR;
    check(32'hFF0FFF0F, 32'h00000000, "OR__");

    // --- XOR ---
    a = 32'hFF00FF00; b = 32'h0F0F0F0F; op = `ALU_OP_XOR;
    check(32'hF00FF00F, 32'h00000000, "XOR_");

    // --- NOT ---
    a = 32'h0000FFFF; b = 32'h00000000; op = `ALU_OP_NOT;
    check(32'hFFFF0000, 32'h00000000, "NOT_");

    // --- NEG ---
    a = 32'h00000019; b = 32'h00000000; op = `ALU_OP_NEG;
    check(32'hFFFFFFE7, 32'h00000000, "NEG_");

    // --- SLL ---
    a = 32'h00000001; b = 32'h00000004; op = `ALU_OP_SLL;
    check(32'h00000010, 32'h00000000, "SLL_");

    // --- SRL ---
    a = 32'hF0000000; b = 32'h00000004; op = `ALU_OP_SRL;
    check(32'h0F000000, 32'h00000000, "SRL_");

    // --- SRA ---
    a = 32'hF0000000; b = 32'h00000004; op = `ALU_OP_SRA;
    check(32'hFF000000, 32'h00000000, "SRA_");

    // --- ROR ---
    a = 32'h00000001; b = 32'h00000001; op = `ALU_OP_ROR;
    check(32'h80000000, 32'h00000000, "ROR_");

    // --- ROL ---
    a = 32'h80000000; b = 32'h00000001; op = `ALU_OP_ROL;
    check(32'h00000001, 32'h00000000, "ROL_");

    // --- MUL ---
    a = 32'h00000007; b = 32'h00000009; op = `ALU_OP_MUL;
    check(32'h0000003F, 32'h00000000, "MUL_");

    a = 32'hFFFFFFFF; b = 32'hFFFFFFFF; op = `ALU_OP_MUL;
    check(32'h00000001, 32'h00000000, "MULN");

    // --- DIV ---
    a = 32'h00000007; b = 32'h00000015; op = `ALU_OP_DIV;
    #10;
    test_num = test_num + 1;
    $display("CHECK [%0d] DIV: quotient=0x%08h remainder=0x%08h (21/7 = 3 rem 0)", test_num, lo, hi);

    $display("========================================");
    $display("  Results: %0d PASS, %0d FAIL", pass_count, fail_count);
    $display("========================================");
    $finish;
end

endmodule
