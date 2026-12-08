###############################################################################
# Created by write_sdc
###############################################################################
current_design exp_mac
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name core_clock -period 0.9000 [get_ports {clk}]
set_propagated_clock [get_clocks {core_clock}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[0]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[1]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[2]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[3]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[4]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[5]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[6]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {a[7]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {a_signed}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[0]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[1]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[2]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[3]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[4]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[5]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[6]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {b[7]}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {b_signed}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {clr}]
set_input_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {en}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[0]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[10]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[11]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[12]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[13]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[14]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[15]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[16]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[17]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[18]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[19]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[1]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[20]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[21]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[22]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[23]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[24]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[25]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[26]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[27]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[28]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[29]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[2]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[30]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[31]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[3]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[4]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[5]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[6]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[7]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[8]}]
set_output_delay 0.1800 -clock [get_clocks {core_clock}] -add_delay [get_ports {acc_out[9]}]
set_false_path\
    -from [get_ports {rst_n}]
###############################################################################
# Environment
###############################################################################
###############################################################################
# Design Rules
###############################################################################
