#=====================================================
# Static Timing Analysis constraints for uart_top
#=====================================================

create_clock -name sys_clk -period 10 [get_ports clk]
set_clock_uncertainty -setup 0.15 [get_clocks sys_clk]
set_clock_uncertainty -hold  0.05 [get_clocks sys_clk]
set_input_delay  2 -clock clk [all_inputs]
set_output_delay 2 -clock clk [all_outputs]
