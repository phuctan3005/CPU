read_liberty /home/tannguyen142/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__ss_100C_1v60.lib

read_verilog alu_netlist.v

link_design alu

# **BẮT BUỘC: gán clock vào INPUT PORT**
create_clock -name clk -period 2.0 [get_ports clock]

# input constraints
set_input_delay 0 -clock clk [get_ports {ain gin sub buswires[*]}]

# output constraints
set_output_delay 0 -clock clk [get_ports {aluout[*]}]

# check timing
report_checks -path_delay max -digits 4 > alu_timing.rpt

