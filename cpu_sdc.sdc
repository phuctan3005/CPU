###############################################################
# Clock 500 MHz
###############################################################
create_clock -name core_clk -period 2.0 [get_ports clock]


###############################################################
# IO delays (board + external device)
###############################################################
set_input_delay  0.3 -clock core_clk [get_ports {din[*]}]
set_input_delay  0.3 -clock core_clk [get_ports run]
set_input_delay  0.3 -clock core_clk [get_ports resetn]

set_output_delay 0.3 -clock core_clk [get_ports {bus[*]}]
set_output_delay 0.3 -clock core_clk [get_ports done]


###############################################################
# Asynchronous reset: exclude from timing analysis
###############################################################
set_false_path -from [get_ports resetn]


###############################################################
# Optional – nếu run chỉ là trigger pulse
# set_false_path -from [get_ports run]
###############################################################
