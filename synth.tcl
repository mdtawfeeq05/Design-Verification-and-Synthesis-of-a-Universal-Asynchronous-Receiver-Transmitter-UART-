#=====================================================
# Synthesis script for uart_top
# Tool    : Synopsys Design Compiler
# Library : SAED32 RVT (typical corner, 0.85V, 25C)
#=====================================================

# 1. Search Path, Library Setup & RTL Elaboration
# Search Paths
set search_path {
    /home/iter_work/KIT/SAED32_EDK/lib/stdcell_rvt/db_nldm/ \
    /home/iter_work/iter2/2341019582/rs9582_3107/UART/ \
}
set target_library {saed32rvt_tt0p85v25c.db}
set link_library   {* saed32rvt_tt0p85v25c.db}

# Analyze & Elaborate RTL
analyze -format verilog {baud.v uart_tx.v uart_rx.v uart_top.v}
elaborate uart_top
current_design uart_top

# Link & Check Design
link
check_design

# 2. Timing & I/O Constraints (50 MHz Clock = 20 ns)
create_clock -name clk -period 10 [get_ports clk]
set_input_delay 2.0 -clock clk [remove_from_collection [all_inputs] [get_ports clk]]
set_output_delay 2.0 -clock clk [all_outputs]
set_driving_cell -lib_cell NBUFFX2_RVT [remove_from_collection [all_inputs] [get_ports clk]]
check_timing

# 3. Synthesis & Optimization
compile_ultra

# 4. Generate Reports & Export Netlist / SDC
# Standard Reports
report_design > report_design.rpt
report_area   > report_area.rpt
report_power  > report_power.rpt
report_qor    > report_qor.rpt
report_cell   > report_cell.rpt

# Capture Hierarchical Cells
set fp [open "get_cells.rpt" w]
foreach_in_collection cell [get_cells -hierarchical *] {
    puts $fp [get_object_name $cell]
}
close $fp

# Timing Reports (Setup & Hold)
report_timing -delay_type max -max_paths 10 > report_timing_setup.rpt
report_timing -delay_type min -max_paths 10 > report_timing_hold.rpt

# Export Synthesized Outputs
write_file -format verilog -hierarchy -output uart_synth.v
write_file -format ddc     -hierarchy -output uart_work.ddc
write_sdc uart_constraints.sdc
