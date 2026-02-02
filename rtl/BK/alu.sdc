############################################################
#  ALU Static Timing Constraints (500 MHz)
#  File: alu.sdc
############################################################

# ===== 1. KHAI BÁO CLOCK =====
# Clock 500 MHz => period = 2 ns
create_clock -name clock -period 2 [get_ports clock]

# ===== 2. INPUT DELAY =====
# Input đến sau clock 0.3 ns (tùy bạn chỉnh, 0.3–0.5 ns thường dùng cho 500MHz)
set_input_delay -clock clock 0.3 [get_ports {ain gin sub buswires[*]}]

# ===== 3. INPUT TRANSITION =====
# Slope của tín hiệu đầu vào (0.05 ns hợp lý ở 500MHz)
set_input_transition 0.05 [get_ports {ain gin sub buswires[*]}]

# ===== 4. OUTPUT DELAY =====
# Output phải ổn định trước cạnh clock 0.3 ns 
set_output_delay -clock clock 0.3 [get_ports {aluout[*] A[*] G[*]}]

# ===== 5. OUTPUT LOAD =====
# Tải đầu ra (0.1 pF giả định)
set_load 0.1 [get_ports {aluout[*] A[*] G[*]}]

############################################################
# END OF FILE
############################################################
unset_path_exceptions -from [all_inputs] -to [all_outputs]
