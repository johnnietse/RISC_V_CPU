# MiniSRC Processor

**ELEC 374 — Queen's University**
32-bit multi-cycle processor implementing a MIPS-inspired instruction set architecture.

---

## Architecture Overview

The MiniSRC executes instructions in a 5-cycle pipeline controlled by a rotating one-hot FSM:

```
┌─────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐    ┌─────────┐
│  FETCH  │───>│  DECODE │───>│ EXECUTE │───>│ MEMORY  │───>│WRITEBACK│
│ Cycle 1 │    │ Cycle 2 │    │ Cycle 3 │    │ Cycle 4 │    │ Cycle 5 │
│ IR←Mem  │    │ RF Read │    │ ALU Op  │    │ Ld/St   │    │ RF Write│
│ PC+=4   │    │ Decode  │    │ Branch  │    │ Port IO │    │         │
└─────────┘    └─────────┘    └─────────┘    └─────────┘    └─────────┘
```

### Key Specifications

| Feature | Detail |
|---------|--------|
| Word size | 32 bits |
| Registers | 16 × 32-bit (R0 = 0) |
| Address space | 32-bit, byte-addressed |
| Memory | 1024 × 32-bit block RAM |
| ALU | CLA adder, Booth multiplier, non-restoring divider, barrel shifter, rotator |
| I/O | 18-bit switch input, 32-bit seven-segment output |
| Target | Altera DE-series (Cyclone V 5CEBA4F23C7) |

## Project Structure

```
MiniSRC/
├── hdl_src/                      # Synthesizable RTL Base
│   ├── system_top/mini_src_top.v # System top-level (board I/O)
│   ├── base_core/                # Processor core
│   │   ├── processor.v           # Control + Datapath wrapper
│   │   ├── datapath.v            # Data path (RF, ALU, muxes)
│   │   ├── register_file.v       # 16×32 register file
│   │   └── reg32.v               # Register primitive
│   ├── fsm_logic/                # Control logic
│   │   ├── control_unit.v        # 5-cycle FSM
│   │   ├── instruction_decoder.v # Field extraction
│   │   └── program_counter.v     # PC + return address
│   ├── arithmetic_unit/          # Arithmetic/Logic Unit
│   │   ├── alu_top.v             # ALU + output mux
│   │   ├── carry_lookahead_adder.v
│   │   ├── multiplier.v          # Booth radix-4
│   │   ├── divider.v             # Non-restoring
│   │   ├── barrel_shifter.v      # SLL/SRL/SRA
│   │   ├── rotator.v             # ROL/ROR
│   │   └── bitwise_*.v           # AND/OR/XOR
│   ├── mem_blocks/               # Memory subsystem
│   │   ├── block_ram.v           # 1024-word BRAM
│   │   └── mmu.v                 # Memory management
│   ├── io_peripherals/           # I/O peripherals
│   │   ├── vga_controller.v      # VGA 640×480 (WIP)
│   │   ├── hex_to_seven_seg.v    # Hex decoder
│   │   └── seven_seg_driver.v    # 8-display driver
│   └── common_utils/             # Infrastructure
│       ├── clock_divider.v       # Parameterizable divider
│       └── button_debounce.v     # Input debouncer
├── shared_headers/               # Header files
│   ├── constants.vh, isa_defs.vh, alu_ops.vh, vga_params.vh
├── verification/                 # Verification/Simulation Environment
│   ├── testbenches/              # Test modules
│   │   ├── tb_processor.v        # System-level test
│   │   ├── tb_alu.v              # ALU verification suite
│   │   ├── tb_register_file.v    # Register file tests
│   │   ├── tb_memory.v           # Block RAM tests
│   │   └── clock_generator.v     # Sim clock
│   ├── sim_macros/encoding_macros.vh # Instruction builders
│   └── sim_scripts/              # ModelSim .do scripts (run tests here)
│       ├── run_processor.do
│       ├── run_alu_tests.do
│       ├── run_regfile_tests.do
│       └── run_memory_tests.do
├── firmware_tools/               # Software environment
│   ├── custom_assembler/srcasm.py# MiniSRC assembler
│   └── test_programs/            # Assembly programs
│       ├── phase4.s              # Full verification test
│       ├── test.s                # Quick I/O test
│       └── program.hex           # Assembled binary
├── pin_mappings/                 # FPGA IO assignments
│   ├── de2_board_pins.csv        # DE2 pin mappings
│   └── pin_assignment_editor.py  # CSV→TCL converter
├── architecture_diagrams/        # Graphical architectures
├── legacy_backup/                # Legacy bus-based design elements
├── mini_src_processor.qpf        # Quartus project
├── mini_src_processor.qsf        # Quartus settings
└── .gitignore
```

## ISA Quick Reference

| Format | Instructions | Encoding |
|--------|-------------|----------|
| **R** | `add sub and or ror rol shr shra shl` | `[op:5][ra:4][rb:4][rc:4][0:15]` |
| **I** | `ld ldi st addi andi ori div mul neg not` | `[op:5][ra:4][rb:4][imm:19]` |
| **B** | `brzr brnz brpl brmi` | `[op:5][ra:4][00:2][cc:2][off:19]` |
| **J** | `jal jr in out mflo mfhi` | `[op:5][ra:4][0:23]` |
| **M** | `nop halt` | `[op:5][0:27]` |

## Building & Running

### FPGA Synthesis
```bash
# Open in Quartus Prime, compile, and program DE2 board
quartus_sh --flow compile mini_src_processor
quartus_pgm -c 1 -m JTAG output_files/mini_src_processor.sof
```

### Assembling Programs
```bash
cd firmware_tools/custom_assembler
python srcasm.py ../test_programs/phase4.s -o ../test_programs/program.hex
```

### Running Simulations
```bash
cd verification/sim_scripts

# Full processor testbench
vsim -do run_processor.do

# Individual unit tests
vsim -do run_alu_tests.do
vsim -do run_regfile_tests.do
vsim -do run_memory_tests.do
```

## Test Coverage

| Test | Module | Validates |
|------|--------|-----------|
| `tb_processor` | Full system | Instruction fetch/decode/execute flow |
| `tb_alu` | ALU | All 14 operations with edge cases |
| `tb_register_file` | Register file | R0=0, 15-reg write/read, dual-port |
| `tb_memory` | Block RAM | Word alignment, sequential access |
| `phase4.s` | Full system | All instructions + branching + I/O |
| `test.s` | Full system | Quick I/O: read → square → halve → display |

## Naming Conventions

| Element | Convention | Example |
|---------|-----------|---------|
| Modules | `snake_case` | `control_unit` |
| Ports | `snake_case` | `mem_data_in` |
| Active-low | `_n` suffix | `rst_n` |
| Selects | `sel_` prefix | `sel_alu_b_imm` |
| Constants | `UPPER_CASE` | `ALU_OP_ADD` |
| Instances | `u_` prefix | `u_alu` |
