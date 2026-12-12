# Post-route static timing of a routed design at one PVT corner (OpenSTA in OpenROAD).
#
#   env ODB=.../6_final.odb SDC=.../6_final.sdc SPEF=.../6_final.spef LIB=<liberty> \
#       CORNER=<name> OUT=<report> openroad -no_init -no_splash -exit scripts/sta_corners.tcl
#
# Driven by scripts/run_corners.sh for the ss / tt / ff corners of the Nangate Open Cell
# Library. Parasitics: the single nangate45 RC model (ORFS extraction) for every corner.
set plat /opt/eda-open/current/flow/platforms/nangate45
read_liberty $::env(LIB)
read_db $::env(ODB)
read_sdc $::env(SDC)
source $plat/setRC.tcl
read_spef $::env(SPEF)
set_propagated_clock [all_clocks]

set out $::env(OUT)
close [open $out w]
set f [open $out a]
puts $f "=== corner $::env(CORNER): [file tail $::env(LIB)], clock period [get_property [get_clocks *] period] ns"
close $f
# worst slack per path class: reg2reg sets f_max; the IO classes depend on the
# assumed input/output delays (20 % of the period, ideal external clock)
proc ws {dly args} {
    set p [find_timing_paths {*}$args -path_delay $dly -group_path_count 1 -endpoint_path_count 1]
    if {[llength $p] == 0} { return NA }
    return [format %.4f [get_property [lindex $p 0] slack]]
}
set regs [all_registers]
set f [open $out a]
foreach dly {max min} {
    puts $f "slack $dly reg2reg [ws $dly -from $regs -to $regs]"
    puts $f "slack $dly in2reg  [ws $dly -from [all_inputs] -to $regs]"
    puts $f "slack $dly reg2out [ws $dly -from $regs -to [all_outputs]]"
}
close $f
report_worst_slack -max -digits 4 >> $out
report_worst_slack -min -digits 4 >> $out
report_tns -max -digits 4 >> $out
report_tns -min -digits 4 >> $out
report_clock_skew -setup -digits 4 >> $out
report_checks -path_delay max -fields {slew cap fanout} -digits 3 >> $out
report_checks -path_delay min -fields {slew cap fanout} -digits 3 >> $out
