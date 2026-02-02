# ===================== USER CONFIG ======================
DESIGN := cpu

TB_TOP  := tb_cpu
TB_FILE := tb_cpu.v
NETLIST := cpu_netlist.v

PDK := /home/tannguyen142/.ciel/sky130A
CELL_LIB  := $(PDK)/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v
PRIMS_LIB := $(PDK)/libs.ref/sky130_fd_sc_hd/verilog/primitives.v
# ========================================================

WORKDIR := work

all: fix-lib gui

# Fix library issue
fix-lib:
	@echo "Fixing sky130 library issue..."
	@if [ ! -d "libs/sky130_fd_sc_hd" ]; then \
		mkdir -p libs/sky130_fd_sc_hd; \
		vlib libs/sky130_fd_sc_hd; \
		vmap sky130_fd_sc_hd libs/sky130_fd_sc_hd; \
		vlog -work sky130_fd_sc_hd \
			+define+SKY130_FD_SC_HD \
			+define+FUNCTIONAL \
			+define+UNIT_DELAY=#1 \
			-suppress 2892 \
			-suppress 2167 \
			$(PRIMS_LIB) $(CELL_LIB); \
	fi

lib: fix-lib
	@echo "Creating work library..."
	vlib $(WORKDIR)
	vmap work $(WORKDIR)

compile: lib
	@echo "Compiling gate-level netlist..."
	vlog -work work \
		+define+SKY130_FD_SC_HD \
		+define+FUNCTIONAL \
		+define+UNIT_DELAY=#1 \
		-suppress 2892 \
		-suppress 2167 \
		$(NETLIST)
	
	@echo "Compiling testbench..."
	vlog -work work \
		+define+SKY130_FD_SC_HD \
		+define+FUNCTIONAL \
		-suppress 2892 \
		$(TB_FILE)
	
	@echo "Compilation completed!"

gui: compile
	vsim -t 1ps -L work -L sky130_fd_sc_hd \
		-voptargs="+acc" \
		work.$(TB_TOP) \
		-do "add wave -r /*; run -all"

run: compile
	vsim -c -t 1ps -L work -L sky130_fd_sc_hd \
		-voptargs="+acc" \
		work.$(TB_TOP) \
		-do "run -all; quit"

# Synthesis với Yosys
synth:
	@echo "Synthesizing with Yosys..."
	yosys -c " \
		read_liberty -lib $(PDK)/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib; \
		read_verilog -sv cpu.v; \
		hierarchy -check -top cpu; \
		proc; opt; fsm; opt; memory; opt; \
		techmap; opt; \
		dfflibmap -liberty $(PDK)/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib; \
		abc -liberty $(PDK)/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib; \
		opt_clean -purge; \
		write_verilog -noattr -norename $(NETLIST); \
	"

clean:
	rm -rf $(WORKDIR) libs transcript vsim.wlf modelsim.ini *.vcd

clean-all: clean
	rm -rf $(NETLIST) yosys.log

.PHONY: all fix-lib lib compile gui run synth clean clean-all