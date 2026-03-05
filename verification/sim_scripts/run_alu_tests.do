# ===========================================================================
# ModelSim — ALU Test Suite
# ===========================================================================

vlib work
vlog +incdir+../../shared_headers \
    ../../hdl_src/arithmetic_unit/bitwise_and.v \
    ../../hdl_src/arithmetic_unit/bitwise_or.v \
    ../../hdl_src/arithmetic_unit/bitwise_xor.v \
    ../../hdl_src/arithmetic_unit/carry_lookahead_adder.v \
    ../../hdl_src/arithmetic_unit/barrel_shifter.v \
    ../../hdl_src/arithmetic_unit/rotator.v \
    ../../hdl_src/arithmetic_unit/divider.v \
    ../../hdl_src/arithmetic_unit/multiplier.v \
    ../../hdl_src/arithmetic_unit/alu_top.v \
    ../../verification/testbenches/tb_alu.v

vsim -t 1ps work.tb_alu
run -all
