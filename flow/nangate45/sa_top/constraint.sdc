# sa_top timing constraints. Clock period from SA_CLK (ns), default 1.2 ns = 833 MHz.
current_design sa_top

set clk_period $::env(SA_CLK)
set clk_io_pct 0.2

create_clock -name core_clock -period $clk_period [get_ports clk]

# asynchronous reset: not timed (de-assertion is synchronised by the integrator, spec sec. 3.1)
set_false_path -from [get_ports rst_n]

set non_clk_in [delete_from_list [all_inputs] [get_ports {clk rst_n}]]
set_input_delay  [expr $clk_period * $clk_io_pct] -clock core_clock $non_clk_in
set_output_delay [expr $clk_period * $clk_io_pct] -clock core_clock [all_outputs]
