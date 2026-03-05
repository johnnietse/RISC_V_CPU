# ===========================================================================
# ModelSim Simulation Script — MiniSRC Processor
# Runs the processor-level testbench with full waveform capture
# ===========================================================================

# Compile design files
vlib work
vlog +incdir+../../shared_headers +incdir+../../verification/sim_macros \
    ../../hdl_src/base_core/reg32.v \
    ../../hdl_src/base_core/register_file.v \
    ../../hdl_src/arithmetic_unit/bitwise_and.v \
    ../../hdl_src/arithmetic_unit/bitwise_or.v \
    ../../hdl_src/arithmetic_unit/bitwise_xor.v \
    ../../hdl_src/arithmetic_unit/carry_lookahead_adder.v \
    ../../hdl_src/arithmetic_unit/barrel_shifter.v \
    ../../hdl_src/arithmetic_unit/rotator.v \
    ../../hdl_src/arithmetic_unit/divider.v \
    ../../hdl_src/arithmetic_unit/multiplier.v \
    ../../hdl_src/arithmetic_unit/alu_top.v \
    ../../hdl_src/fsm_logic/instruction_decoder.v \
    ../../hdl_src/fsm_logic/program_counter.v \
    ../../hdl_src/fsm_logic/control_unit.v \
    ../../hdl_src/base_core/datapath.v \
    ../../hdl_src/base_core/processor.v \
    ../../verification/testbenches/clock_generator.v \
    ../../verification/testbenches/tb_processor.v

# Launch simulation
vsim -t 1ps work.tb_processor

# Add key signals to waveform viewer
add wave -divider "Clock & Reset"
add wave /tb_processor/clk
add wave /tb_processor/rst_n

add wave -divider "Memory Interface"
add wave -hex /tb_processor/proc_mem_addr
add wave -hex /tb_processor/proc_mem_data_in
add wave -hex /tb_processor/proc_mem_data_out
add wave /tb_processor/mem_read
add wave /tb_processor/mem_write

add wave -divider "Control Unit"
add wave /tb_processor/u_proc/u_control/cycle
add wave -hex /tb_processor/u_proc/u_control/ir_value
add wave -hex /tb_processor/u_proc/u_control/dec_opcode

add wave -divider "Register File"
add wave -hex /tb_processor/u_proc/u_datapath/u_regfile/read_data_a
add wave -hex /tb_processor/u_proc/u_datapath/u_regfile/read_data_b
add wave -hex /tb_processor/u_proc/u_datapath/u_regfile/write_data

add wave -divider "ALU"
add wave -hex /tb_processor/u_proc/u_datapath/u_alu/operand_a
add wave -hex /tb_processor/u_proc/u_datapath/u_alu/operand_b
add wave -hex /tb_processor/u_proc/u_datapath/u_alu/alu_op
add wave -hex /tb_processor/u_proc/u_datapath/u_alu/result_lo
add wave -hex /tb_processor/u_proc/u_datapath/u_alu/result_hi

# Run simulation
run 5000ns
