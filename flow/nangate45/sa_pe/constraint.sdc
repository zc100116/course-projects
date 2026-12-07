create_clock -name core_clock -period 1.2 [get_ports clk]
set_false_path -from [get_ports rst_n]
set_input_delay  0.24 -clock core_clock [delete_from_list [all_inputs] [get_ports {clk rst_n}]]
set_output_delay 0.24 -clock core_clock [all_outputs]
