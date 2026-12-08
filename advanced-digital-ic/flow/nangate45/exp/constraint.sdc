# Clock period comes from the EXP_CLK make variable (ns).
set clk_period $::env(EXP_CLK)
set clk_io_pct 0.2

create_clock -name core_clock -period $clk_period [get_ports clk]
set non_clk_in [delete_from_list [all_inputs] [get_ports clk]]
if {[llength [get_ports -quiet rst_n]]} {
    set_false_path -from [get_ports rst_n]
    set non_clk_in [delete_from_list $non_clk_in [get_ports rst_n]]
}
set_input_delay  [expr $clk_period * $clk_io_pct] -clock core_clock $non_clk_in
set_output_delay [expr $clk_period * $clk_io_pct] -clock core_clock [all_outputs]
