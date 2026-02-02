# --------- cấu hình người dùng ---------
DESIGN := cp
TB     := $(DESIGN).v
NETLIST := $(DESIGN).synthesis.v

PDK := /home/user/openlane/pdks/sky130A
CELL_LIB := $(PDK)/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v
# ---------------------------------------

WORKDIR := work

all: gui

lib:
	vlib $(WORKDIR)
	vmap work $(WORKDIR)

compile: lib
	vlog -sv +define+FUNCTIONAL $(CELL_LIB)
	vlog -sv $(NETLIST)
	vlog -sv $(TB)

# chạy mô phỏng và xem waveform GUI
gui: compile
	vsim work.$(TB:.v=) -do "add wave *; run -all"

clean:
	rm -rf $(WORKDIR) transcript vsim.wlf

.PHONY: all lib compile gui clean
