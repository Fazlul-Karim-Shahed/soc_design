# ==============================================================================
# Vivado SystemVerilog Simulation Makefile
# ==============================================================================
# Location: Makefile (Root directory: soc_design)
#
# Quick Start:
#   make              - Assemble, compile, elaborate, and run simulation (batch mode)
#   make assemble     - Regenerate program.hex from program.asm
#   make compile      - Compile RTL and testbench using xvlog
#   make elab         - Elaborate design snapshot using xelab
#   make sim / make run - Run batch simulation using xsim
#   make waves / gui  - Launch Vivado Simulator GUI with waveforms
#   make compile_rtl  - Syntax check RTL files only
#   make compile_tb   - Syntax check Testbench files only
#   make clean        - Remove all generated simulation files and logs
#   make help         - Display this help message
# ==============================================================================

# ------------------------------------------------------------------------------
# Project Paths
# ------------------------------------------------------------------------------
PROJ_ROOT     ?= $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
FLIST_DIR     ?= $(PROJ_ROOT)/flist
VERIF_DIR     ?= $(PROJ_ROOT)/verif
RTL_DIR       ?= $(PROJ_ROOT)/rtl
SOFTWARE_DIR  ?= $(PROJ_ROOT)/software

# Assembler & Data files
ASM_FILE      ?= $(RTL_DIR)/data/program.asm
HEX_FILE      ?= $(RTL_DIR)/data/program.hex
PYTHON        ?= python3

# Filelists
SIM_FLIST     ?= $(FLIST_DIR)/sim.f
RTL_FLIST     ?= $(FLIST_DIR)/rtl.f
TB_FLIST      ?= $(VERIF_DIR)/flist/tb.f

# ------------------------------------------------------------------------------
# Simulation Parameters
# ------------------------------------------------------------------------------
TOP_TB        ?= tb_cpu_core
SNAPSHOT      ?= $(TOP_TB)_sim
TIMESCALE     ?= 1ns/1ps
DEBUG_LEVEL   ?= typical

# ------------------------------------------------------------------------------
# EDA Tools (Vivado)
# ------------------------------------------------------------------------------
VIVADO_DIR    ?= $(patsubst %/bin/xvlog,%,$(lastword $(sort $(wildcard /tools/*/Vivado/bin/xvlog /opt/Xilinx/Vivado/*/bin/xvlog))))
ifeq ($(shell command -v xvlog 2>/dev/null),)
  ifneq ($(VIVADO_DIR),)
    export XILINX_VIVADO := $(VIVADO_DIR)
    export PATH          := $(VIVADO_DIR)/bin:$(PATH)
  endif
endif

XVLOG         ?= xvlog
XELAB         ?= xelab
XSIM          ?= xsim

# ------------------------------------------------------------------------------
# Targets
# ------------------------------------------------------------------------------
.PHONY: all sim run compile elab waves gui compile_rtl compile_tb assemble clean help

all: sim

# Assemble: regenerate program.hex from program.asm
assemble:
	@echo "=========================================================="
	@echo " [ASM] Assembling $(ASM_FILE)..."
	@echo "=========================================================="
	cd $(SOFTWARE_DIR) && $(PYTHON) assemble.py
	@echo " Hex file updated: $(HEX_FILE)"

# Compile full simulation suite (RTL + TB)
compile: assemble clean
	@echo "=========================================================="
	@echo " [XVLOG] Compiling SystemVerilog files..."
	@echo "=========================================================="
	cd $(PROJ_ROOT) && $(XVLOG) --sv -f $(SIM_FLIST)

# Elaborate design snapshot
elab: compile
	@echo "=========================================================="
	@echo " [XELAB] Elaborating design snapshot: $(SNAPSHOT)..."
	@echo "=========================================================="
	cd $(PROJ_ROOT) && $(XELAB) -top $(TOP_TB) -snapshot $(SNAPSHOT) --timescale $(TIMESCALE) -debug $(DEBUG_LEVEL)

# Run simulation in CLI batch mode
sim: elab
	@echo "=========================================================="
	@echo " [XSIM] Running simulation (batch mode)..."
	@echo "=========================================================="
	cd $(PROJ_ROOT) && $(XSIM) $(SNAPSHOT) -runall

run: sim

# Run simulation with GUI / Waveform viewer
waves: elab
	@echo "=========================================================="
	@echo " [XSIM] Launching simulation in Vivado GUI..."
	@echo "=========================================================="
	cd $(PROJ_ROOT) && $(XSIM) $(SNAPSHOT) -gui

gui: waves

# Compile RTL only (for quick syntax checking)
compile_rtl:
	@echo "=========================================================="
	@echo " [XVLOG] Compiling RTL design files only..."
	@echo "=========================================================="
	cd $(PROJ_ROOT) && $(XVLOG) --sv -f $(RTL_FLIST)

# Compile Testbench only (for quick syntax checking)
compile_tb:
	@echo "=========================================================="
	@echo " [XVLOG] Compiling Verification files only..."
	@echo "=========================================================="
	cd $(PROJ_ROOT) && $(XVLOG) --sv -f $(TB_FLIST)

# Clean simulation artifacts
clean:
	@echo "=========================================================="
	@echo " Cleaning simulation artifacts..."
	@echo "=========================================================="
	cd $(PROJ_ROOT) && rm -rf xsim.dir *.log *.pb *.jou *.wdb *.vcd .Xil
	rm -rf $(VERIF_DIR)/xsim.dir $(VERIF_DIR)/*.log $(VERIF_DIR)/*.pb $(VERIF_DIR)/*.jou $(VERIF_DIR)/*.wdb $(VERIF_DIR)/*.vcd $(VERIF_DIR)/.Xil
	@echo " Clean completed."

# Help message
help:
	@echo "=================================================================="
	@echo " Vivado SystemVerilog Simulation Makefile"
	@echo "=================================================================="
	@echo " Targets:"
	@echo "   make / make sim   : Assemble, compile, elaborate, and simulate"
	@echo "   make assemble     : Convert program.asm to program.hex"
	@echo "   make compile      : Compile RTL and TB files using xvlog"
	@echo "   make elab         : Elaborate snapshot using xelab"
	@echo "   make waves / gui  : Run simulation with Vivado GUI viewer"
	@echo "   make compile_rtl  : Syntax check RTL files only"
	@echo "   make compile_tb   : Syntax check Testbench files only"
	@echo "   make clean        : Remove all simulation artifacts and logs"
	@echo "   make help         : Display this help message"
	@echo "=================================================================="
