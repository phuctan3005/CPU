# ============================
# SDC for Combinational ALU/CLA
# ============================

# 1. Tạo virtual clock (5ns)
create_clock -name VCLK -period 5

# 2. Input delay relative to virtual clock
set_input_delay 0.2 -clock VCLK [all_inputs]

# 3. Output delay relative to virtual clock
set_output_delay 0.2 -clock VCLK [all_outputs]

# 4. Đặt cell lái (driver) cho input
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 [all_inputs]

# 5. Đặt tải giả lập cho output
set_load 0.05 [all_outputs]
