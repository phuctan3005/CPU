#read_liberty  /home/tannguyen142/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__ff_n40C_1v95.lib
#read_liberty  /home/tannguyen142/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
read_liberty /home/tannguyen142/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__ss_100C_1v60.lib

read_verilog alu_netlist.v

link_design alu

read_sdc alu.sdc
report_checks -path_delay min_max > alu_report.txt

report_checks -format full