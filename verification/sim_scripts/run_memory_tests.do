# ===========================================================================
# ModelSim — Block RAM Test Suite
# ===========================================================================

vlib work
vlog +incdir+../../shared_headers \
    ../../hdl_src/mem_blocks/block_ram.v \
    ../../verification/testbenches/tb_memory.v

vsim -t 1ps work.tb_memory
run -all
