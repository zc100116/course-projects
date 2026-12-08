# ORFS config for the PE-level design-space experiments (E1-E3).
# Selected per run through make variables (see scripts/run_exp.py):
#   EXP_TOP     exp_mac | exp_mulr
#   EXP_PARAMS  top-level parameters, e.g. "ARCH 1 CPA_ARCH 2"
#   EXP_CLK     clock period in ns
PROJ_ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/../../..)

export EXP_TOP    ?= exp_mac
export EXP_PARAMS ?= ARCH 1 CPA_ARCH 2
export EXP_CLK    ?= 1.5

export DESIGN_NAME     = $(EXP_TOP)
export DESIGN_NICKNAME = exp
export PLATFORM        = nangate45

export VERILOG_FILES = $(sort $(wildcard $(PROJ_ROOT)/rtl/pe/*.v $(PROJ_ROOT)/rtl/pe/gen/*.v \
                                         $(PROJ_ROOT)/rtl/exp/*.v $(PROJ_ROOT)/rtl/exp/gen/*.v))
export VERILOG_TOP_PARAMS = $(EXP_PARAMS)
export SDC_FILE      = $(PROJ_ROOT)/flow/nangate45/exp/constraint.sdc

export CORE_UTILIZATION ?= 40
export PLACE_DENSITY_LB_ADDON = 0.20
export TNS_END_PERCENT = 100
export PDN_TCL ?= $(FLOW_HOME)/designs/nangate45/gcd/grid_strategy-M1-M4-M7.tcl
