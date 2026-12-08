# Post-route power of the 8x8 array with simulated switching activity (OpenSTA in OpenROAD).
#
#   env ODB=.../6_final.odb SDC=.../6_final.sdc SPEF=.../6_final.spef \
#       VCD=<gate-level sim dump> T0=<ps> T1=<ps> OUT=<report> \
#       openroad -no_init -no_splash -exit scripts/power_vcd.tcl
#
# 1. default activity (what ORFS reports: 10 % toggle rate on inputs, propagated)
# 2. activity annotated from the VCD of the gate-level workload simulation, restricted
#    to the streaming window [T0, T1] (pipeline fill/drain excluded)
set plat /opt/eda-open/current/flow/platforms/nangate45
read_db $::env(ODB)
read_liberty $plat/lib/NangateOpenCellLibrary_typical.lib
read_sdc $::env(SDC)
source $plat/setRC.tcl
read_spef $::env(SPEF)
set_propagated_clock [all_clocks]

set out $::env(OUT)
proc note {msg} { global out; set f [open $out a]; puts $f $msg; close $f; puts $msg }
close [open $out w]

note "=== post-route power, nangate45 typical, clock [get_property [get_clocks *] period] ns"
note "=== (1) default activity"
report_power -digits 4 >> $out

read_vcd -scope sa_top -begin_time $::env(T0) -end_time $::env(T1) $::env(VCD)
note "=== (2) VCD activity: gate-level simulation of the routed netlist, window $::env(T0) .. $::env(T1) ps (VCD time unit)"
report_power -digits 4 >> $out
