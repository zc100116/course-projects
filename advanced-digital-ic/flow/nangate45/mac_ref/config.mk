# ORFS config: behavioral reference MAC (baseline "A", '*' left to the tools)
PROJ_ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/../../..)

export DESIGN_NAME     = mac_ref
export DESIGN_NICKNAME = mac_ref
export PLATFORM        = nangate45

export VERILOG_FILES = $(PROJ_ROOT)/rtl/ref/mac_ref.v
export SDC_FILE      = $(PROJ_ROOT)/flow/nangate45/mac_ref/constraint.sdc

export CORE_UTILIZATION ?= 40
export PLACE_DENSITY_LB_ADDON = 0.20
export TNS_END_PERCENT = 100
# small block: reuse the finer PDN pitch that ORFS uses for gcd
export PDN_TCL ?= $(FLOW_HOME)/designs/nangate45/gcd/grid_strategy-M1-M4-M7.tcl
