# run_sta_reports.tcl
# Script for OpenSTA 2.4.0
# Generates full timing reports: full_report, io_timing, per-path-type, clock skew, WNS/TNS, top N critical paths.
# Usage: sta run_sta_reports.tcl
# Ensure files: cpu_netlist.v, cpu_sdc.sdc, liberty path are correct.

###############################################################
# Config - chỉnh đường dẫn nếu cần
###############################################################
set LIB_PATH "/home/tannguyen142/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__ss_100C_1v60.lib"
set VERILOG_NETLIST "cpu_netlist.v"
set SDC_FILE "cpu_sdc.sdc"
set REPORT_DIR "reports"
set CRITICAL_TOPN 20    ;# số đường critical path xuất (top N)

###############################################################
# 0. Tạo thư mục chứa report
###############################################################
file mkdir $REPORT_DIR

###############################################################
# 1. Đọc libraries, netlist, link design, read sdc
###############################################################
puts "==> Read liberty: $LIB_PATH"
read_liberty $LIB_PATH

puts "==> Read verilog: $VERILOG_NETLIST"
read_verilog $VERILOG_NETLIST

puts "==> Link design: cpu"
link_design cpu

puts "==> Read SDC: $SDC_FILE"
read_sdc $SDC_FILE

###############################################################
# 2. Basic global reports: WNS / TNS / worst slack
###############################################################
puts "==> Writing WNS / TNS / worst slack ..."
report_wns -digits 4 > ${REPORT_DIR}/wns.txt
report_tns -digits 4 > ${REPORT_DIR}/tns.txt
report_worst_slack -digits 4 > ${REPORT_DIR}/worst_slack.txt

###############################################################
# 3. Full path report (most detailed available in 2.4.0)
###############################################################
puts "==> Writing FULL timing report (min+max, full format, extra fields) ..."
report_checks \
    -path_delay min_max \
    -format full \
    -fields {slew capacitance fanout nets input_pins hierarchical_pins} \
    -unique_paths_to_endpoint \
    -digits 4 \
    > ${REPORT_DIR}/full_timing_report.txt

###############################################################
# 4. I/O timing (input_delay/output_delay)
###############################################################
puts "==> Writing IO timing report ..."
report_checks -fields {input_delay output_delay} -digits 4 > ${REPORT_DIR}/io_timing.txt

###############################################################
# 5. Per-path-type reports: Inputs->FF, FF->FF, FF->Outputs, Inputs->Outputs
###############################################################
puts "==> Writing Inputs -> FF ..."
report_checks \
    -from [all_inputs] \
    -to [all_registers -data_pins] \
    -path_delay min_max \
    -format full \
    -digits 4 \
    > ${REPORT_DIR}/input_to_ff.txt

puts "==> Writing FF -> FF ..."
report_checks \
    -from [all_registers -output_pins] \
    -to [all_registers -data_pins] \
    -path_delay min_max \
    -format full \
    -digits 4 \
    > ${REPORT_DIR}/ff_to_ff.txt

puts "==> Writing FF -> Outputs ..."
report_checks \
    -from [all_registers -output_pins] \
    -to [all_outputs] \
    -path_delay min_max \
    -format full \
    -digits 4 \
    > ${REPORT_DIR}/ff_to_output.txt

puts "==> Writing Inputs -> Outputs (combinational) ..."
report_checks \
    -from [all_inputs] \
    -to [all_outputs] \
    -path_delay min_max \
    -unconstrained \
    -format full \
    -digits 4 \
    > ${REPORT_DIR}/input_to_output.txt

###############################################################
# 6. Clock reports
###############################################################
puts "==> Writing clock properties & skew ..."
report_clock_properties > ${REPORT_DIR}/clock_properties.txt
report_clock_min_period -include_port_paths > ${REPORT_DIR}/clock_min_period.txt
report_clock_skew -setup -digits 4 > ${REPORT_DIR}/clock_skew_setup.txt
report_clock_skew -hold -digits 4 > ${REPORT_DIR}/clock_skew_hold.txt

###############################################################
# 7. Top N critical paths (worst setup paths)
###############################################################
puts "==> Writing top ${CRITICAL_TOPN} critical setup paths ..."
report_checks -path_delay max -endpoint_count $CRITICAL_TOPN -sort_by_slack -digits 4 > ${REPORT_DIR}/critical_top${CRITICAL_TOPN}_setup.txt

puts "==> Writing top ${CRITICAL_TOPN} critical hold paths ..."
report_checks -path_delay min -endpoint_count $CRITICAL_TOPN -sort_by_slack -digits 4 > ${REPORT_DIR}/critical_top${CRITICAL_TOPN}_hold.txt

###############################################################
# 8. Additional helpful/debug reports
###############################################################
puts "==> Writing timing edges (useful for arc-level debug) ..."

# Collect report output into variable
set edges_report [with_output_to_variable temp { report_edges }]

# Write to file manually
set fp [open "${REPORT_DIR}/timing_edges.txt" w]
puts $fp $edges_report
close $fp

puts "==> Writing delay calculation details (dcalc) for debugging arcs - sample/limited"
puts "==> (Skipped detailed report_dcalc by default; enable manually if needed)"
###############################################################
# 9. End
###############################################################
puts "=== STA REPORTS GENERATED in $REPORT_DIR ==="
