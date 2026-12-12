###############################################################################
# Created by write_sdc
###############################################################################
current_design mac_ref
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name core_clock -period 2.0000 [get_ports {clk}]
set_propagated_clock [get_clocks {core_clock}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[0]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[1]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[2]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[3]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[4]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[5]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[6]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[7]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {a_signed}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[0]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[1]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[2]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[3]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[4]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[5]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[6]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[7]}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {b_signed}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {clr}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {en}]
set_input_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {rst_n}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[0]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[10]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[11]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[12]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[13]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[14]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[15]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[16]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[17]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[18]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[19]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[1]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[20]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[21]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[22]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[23]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[24]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[25]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[26]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[27]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[28]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[29]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[2]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[30]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[31]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[3]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[4]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[5]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[6]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[7]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[8]}]
set_output_delay 0.4000 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc[9]}]
###############################################################################
# Environment
###############################################################################
###############################################################################
# Design Rules
###############################################################################
