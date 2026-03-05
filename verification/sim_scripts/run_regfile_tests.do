# ===========================================================================
# ModelSim — Register File Test Suite
# ===========================================================================

vlib work
vlog +incdir+../../shared_headers \
    ../../hdl_src/base_core/reg32.v \
    ../../hdl_src/base_core/register_file.v \
    ../../verification/testbenches/tb_register_file.v

vsim -t 1ps work.tb_register_file
run -all
