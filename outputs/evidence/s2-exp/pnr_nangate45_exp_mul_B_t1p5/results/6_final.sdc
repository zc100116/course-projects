###############################################################################
# Created by write_sdc
###############################################################################
current_design exp_mulr
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name core_clock -period 1.5000 [get_ports {clk}]
set_propagated_clock [get_clocks {core_clock}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[0]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[1]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[2]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[3]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[4]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[5]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[6]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[7]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a_signed}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[0]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[1]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[2]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[3]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[4]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[5]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[6]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[7]}]
set_input_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b_signed}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[0]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[10]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[11]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[12]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[13]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[14]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[15]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[16]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[17]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[1]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[2]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[3]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[4]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[5]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[6]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[7]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[8]}]
set_output_delay 0.3000 -clock [get_clocks {core_clock}] -add_delay [get_ports {p_out[9]}]
###############################################################################
# Environment
###############################################################################
###############################################################################
# Design Rules
###############################################################################
