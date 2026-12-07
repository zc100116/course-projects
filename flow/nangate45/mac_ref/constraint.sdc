current_design mac_ref

set clk_period 2.0
set clk_io_pct 0.2

create_clock -name core_clock -period $clk_period [get_ports clk]
set_input_delay  [expr $clk_period * $clk_io_pct] -clock core_clock [delete_from_list [all_inputs] [get_ports clk]]
set_output_delay [expr $clk_period * $clk_io_pct] -clock core_clock [all_outputs]
