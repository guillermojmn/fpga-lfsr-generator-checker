# Cocotb simulation Makefile
# Simulator: GHDL (open-source VHDL simulator)
# To use ModelSim/Questa instead: set SIM=modelsim or SIM=questa

TOPLEVEL_LANG = vhdl
SIM           = ghdl

VHDL_SOURCES = \
    ../src/bit_generator.vhd         \
    ../src/bit_checker.vhd           \
    ../src/demux.vhd                 \
    ../src/generator_checker_top.vhd

TOPLEVEL = generator_checker_top
MODULE   = test_generator_checker

# Save waveform for inspection with GTKWave
WAVES    = 1
SIM_ARGS += --wave=wave.ghw

include $(shell cocotb-config --makefiles)/Makefile.sim
