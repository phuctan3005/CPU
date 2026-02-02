# simplified_analysis.tcl - Phân tích timing không dùng WNS/TNS

# Basic setup
#read_liberty /home/tannguyen142/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__ss_100C_1v60.lib
#SS
#read_liberty /home/tannguyen142/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__ff_n40C_1v95.lib
#FF
read_liberty /home/tannguyen142/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
#TT

read_verilog alu_netlist.v
link_design alu

# Clock and constraints
create_clock -name clk -period 2.0 [get_ports clock]
set_input_delay 0 -clock clk [get_ports {ain gin sub buswires[*]}]
set_output_delay 0 -clock clk [get_ports {aluout[*]}]

# ============================================================================
# MAIN ANALYSIS - KHÔNG DÙNG WNS/TNS
# ============================================================================

proc auto_analyze_timing_report {} {
    puts "========================================================================"
    puts "PHÂN TÍCH TIMING REPORT (KHÔNG DÙNG WNS/TNS)"
    puts "========================================================================"
    
    # Bước 1: Tạo timing report
    set timing_report "timing_analysis.rpt"
    report_checks -path_delay max -format full -digits 4 > $timing_report
    puts "✓ Đã tạo timing report: $timing_report"
    
    # Bước 2: Phân tích timing report để trích xuất cell types
    set cell_types [extract_cell_types_from_report $timing_report]
    
    # Bước 3: Phân tích chi tiết từng cell type
    foreach cell_type $cell_types {
        analyze_cell_type_simple $cell_type $timing_report
    }
    
    # Bước 4: Phân tích critical path
    analyze_critical_path $timing_report
    
    puts "\n========================================================================"
    puts "HOÀN THÀNH PHÂN TÍCH"
    puts "========================================================================"
}

# Trích xuất cell types từ timing report
proc extract_cell_types_from_report {report_file} {
    set cell_types {}
    
    if {[catch {open $report_file r} fh]} {
        puts " Không thể mở file: $report_file"
        return {}
    }
    
    while {[gets $fh line] >= 0} {
        if {[regexp {\(([^)]+)\)} $line -> cell_type]} {
            if {[string match "sky130_fd_sc_hd__*" $cell_type] && 
                ![info exists seen($cell_type)]} {
                lappend cell_types $cell_type
                set seen($cell_type) 1
            }
        }
    }
    close $fh
    
    puts "✓ Tìm thấy [llength $cell_types] cell types: $cell_types"
    return $cell_types
}

# Phân tích đơn giản cho một cell type
proc analyze_cell_type_simple {cell_type timing_report} {
    set report_file "${cell_type}_analysis.rpt"
    
    if {[catch {open $report_file w} fh]} {
        puts "Không thể tạo file: $report_file"
        return
    }
    
    puts $fh "========================================================================"
    puts $fh "PHÂN TÍCH CELL: $cell_type"
    puts $fh "========================================================================"
    
    # Phân tích đặc tính cell
    analyze_cell_properties_simple $cell_type $fh
    
    # Phân tích timing từ report
    analyze_timing_simple $cell_type $timing_report $fh
    
    # Phân tích nguyên nhân delay
    analyze_delay_causes_simple $cell_type $fh
    
    close $fh
    puts "✓ Đã tạo báo cáo: $report_file"
}

# Phân tích đặc tính cell
proc analyze_cell_properties_simple {cell_type fh} {
    puts $fh "A. THÔNG TIN CELL TYPE"
    puts $fh "──────────────────────"
    
    if {[regexp {dfxtp} $cell_type]} {
        puts $fh "• Loại: D Flip-Flop (Sequential)"
        puts $fh "• Chức năng: Lưu trữ dữ liệu"
        puts $fh "• Delay điển hình: 0.5-0.6ns (SS corner)"
    } elseif {[regexp {maj3} $cell_type]} {
        puts $fh "• Loại: Majority Gate (Combinational)" 
        puts $fh "• Chức năng: Output = 1 khi ≥2 inputs = 1"
        puts $fh "• Delay điển hình: 0.8-0.9ns (SS corner)"
    } elseif {[regexp {mux2} $cell_type]} {
        puts $fh "• Loại: 2-input Multiplexer"
        puts $fh "• Delay điển hình: 0.7-0.8ns (SS corner)"
    } elseif {[regexp {xor2} $cell_type]} {
        puts $fh "• Loại: XOR Gate"
        puts $fh "• Delay điển hình: 0.6-0.8ns (SS corner)"
    } elseif {[regexp {a21boi} $cell_type]} {
        puts $fh "• Loại: AND-OR-INVERT Gate"
        puts $fh "• Delay điển hình: 0.4-0.5ns (SS corner)"
    }
    puts $fh ""
}

# Phân tích timing đơn giản
proc analyze_timing_simple {cell_type timing_report fh} {
    puts $fh "B. PHÂN TÍCH TIMING"
    puts $fh "───────────────────"
    
    if {[catch {open $timing_report r} report_fh]} {
        puts $fh " Không thể đọc timing report"
        return
    }
    
    set total_delay 0
    set delay_count 0
    set min_delay 999
    set max_delay 0
    
    while {[gets $report_fh line] >= 0} {
        if {[string match "*$cell_type*" $line]} {
            if {[regexp {(\d+\.\d+)\s+\d+\.\d+\s+\S} $line -> delay]} {
                set delay [expr {double($delay)}]
                set total_delay [expr {$total_delay + $delay}]
                incr delay_count
                if {$delay < $min_delay} { set min_delay $delay }
                if {$delay > $max_delay} { set max_delay $delay }
            }
        }
    }
    close $report_fh
    
    if {$delay_count > 0} {
        set avg_delay [expr {$total_delay / $delay_count}]
        puts $fh "• Số lần xuất hiện: $delay_count"
        puts $fh "• Delay trung bình: [format "%.4f" $avg_delay] ns"
        puts $fh "• Delay nhỏ nhất: [format "%.4f" $min_delay] ns"
        puts $fh "• Delay lớn nhất: [format "%.4f" $max_delay] ns"
        
        # So sánh với expected
        set expected [get_expected_delay $cell_type]
        if {$expected > 0} {
            set ratio [expr {$avg_delay / $expected}]
            puts $fh "• So với expected ($expected ns): [format "%.1f" $ratio]x"
        }
    } else {
        puts $fh "• Không có dữ liệu timing cho cell type này"
    }
    puts $fh ""
}

# Phân tích nguyên nhân delay đơn giản
proc analyze_delay_causes_simple {cell_type fh} {
    puts $fh "C. NGUYÊN NHÂN DELAY"
    puts $fh "────────────────────"
    
    puts $fh "• Cell Internal:"
    if {[regexp {maj3} $cell_type]} {
        puts $fh "  - Logic 3-input phức tạp"
        puts $fh "  - Nhiều transistor stages"
    } elseif {[regexp {dfxtp} $cell_type]} {
        puts $fh "  - Clock-to-Q propagation"
        puts $fh "  - Master-slave latch switching"
    }
    
    puts $fh "• External Factors:"
    puts $fh "  - Output load capacitance"
    puts $fh "  - Input slew rate"
    puts $fh "  - Fanout"
    
    puts $fh "• Environmental:"
    puts $fh "  - SS corner (Slow-Slow transistors)"
    puts $fh "  - Temperature 100°C"
    puts $fh "  - Voltage 1.60V"
    puts $fh ""
}

# Lấy expected delay
proc get_expected_delay {cell_type} {
    if {[regexp {dfxtp} $cell_type]} { return 0.55 }
    if {[regexp {maj3} $cell_type]} { return 0.85 }
    if {[regexp {mux2} $cell_type]} { return 0.75 }
    if {[regexp {xor2} $cell_type]} { return 0.70 }
    if {[regexp {a21boi} $cell_type]} { return 0.45 }
    return 0.50
}

# Phân tích critical path
proc analyze_critical_path {timing_report} {
    set critical_file "critical_path_analysis.rpt"
    
    if {[catch {open $critical_file w} fh]} {
        puts "Không thể tạo critical path analysis"
        return
    }
    
    puts $fh "========================================================================"
    puts $fh "PHÂN TÍCH CRITICAL PATH"
    puts $fh "========================================================================"
    
    # Tìm path dài nhất từ timing report
    if {[catch {open $timing_report r} report_fh]} {
        puts $fh "Không thể đọc timing report"
        close $fh
        return
    }
    
    set max_path_delay 0
    set critical_path ""
    set current_path ""
    set in_path false
    
    while {[gets $report_fh line] >= 0} {
        if {[string match "Startpoint:*" $line]} {
            set in_path true
            set current_path $line
        } elseif {[string match "---------" $line] && $in_path} {
            set in_path false
            # Tính tổng delay của path
            set path_delay [calculate_path_delay $current_path]
            if {$path_delay > $max_path_delay} {
                set max_path_delay $path_delay
                set critical_path $current_path
            }
            set current_path ""
        } elseif {$in_path} {
            append current_path "\n$line"
        }
    }
    close $report_fh
    
    puts $fh "• Critical path delay: [format "%.4f" $max_path_delay] ns"
    puts $fh "• Clock period: 2.0 ns"
    puts $fh "• Độ trễ: [format "%.4f" [expr {$max_path_delay - 2.0}]] ns"
    puts $fh ""
    
    # Phân tích cell distribution trong critical path
    if {$critical_path != ""} {
        set cell_count {}
        set lines [split $critical_path "\n"]
        foreach line $lines {
            if {[regexp {\(([^)]+)\)} $line -> cell_type]} {
                if {[string match "sky130_fd_sc_hd__*" $cell_type]} {
                    if {![info exists cell_count($cell_type)]} {
                        set cell_count($cell_type) 0
                    }
                    incr cell_count($cell_type)
                }
            }
        }
        
        puts $fh "PHÂN BỐ CELLS TRONG CRITICAL PATH:"
        foreach {cell count} [array get cell_count] {
            puts $fh "  - $cell: $count instances"
        }
    }
    
    close $fh
    puts "✓ Đã tạo critical path analysis: $critical_file"
}

# Tính tổng delay của một path
proc calculate_path_delay {path_text} {
    set total_delay 0
    set lines [split $path_text "\n"]
    
    foreach line $lines {
        if {[regexp {\d+\.\d+\s+(\d+\.\d+)\s+.*\(} $line -> accumulated_time]} {
            set total_delay [expr {double($accumulated_time)}]
        }
    }
    
    return $total_delay
}

# ============================================================================
# RUN ANALYSIS
# ============================================================================

# Chạy phân tích
auto_analyze_timing_report

# Hiển thị kết quả
puts "\nCÁC BÁO CÁO ĐÃ ĐƯỢC TẠO:"
puts "────────────────────────────────────────────────────"
puts "• timing_analysis.rpt          - Timing report gốc"
puts "• critical_path_analysis.rpt   - Phân tích critical path"

set cell_types [extract_cell_types_from_report "timing_analysis.rpt"]
foreach cell_type $cell_types {
    puts "• ${cell_type}_analysis.rpt - Phân tích $cell_type"
}

puts "\nTRỌNG TÂM TỐI ƯU:"
puts "────────────────────────────────────────────────────" 
puts "• Tập trung vào các cells có delay cao (MAJ3, MUX2)"
puts "• Xem critical_path_analysis.rpt để biết path tồi nhất"
puts "• So sánh delay thực tế vs expected delay"