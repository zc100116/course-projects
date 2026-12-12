# ORFS config: the INT8 systolic-array core (spec v1.0), nangate45.
# Clock gating: two CLKGATE_X1 per PE, instantiated in the RTL (rtl/pe/sa_cells.v sa_icg).
PROJ_ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/../../..)

export SA_N   ?= 8
export SA_CLK ?= 1.2

export DESIGN_NAME     = sa_top
export DESIGN_NICKNAME = sa_top
export PLATFORM        = nangate45

export VERILOG_FILES = $(PROJ_ROOT)/rtl/pe/sa_cells.v \
                       $(PROJ_ROOT)/rtl/pe/sa_booth9.v \
                       $(PROJ_ROOT)/rtl/pe/gen/sa_tree_mac.v \
                       $(PROJ_ROOT)/rtl/pe/gen/sa_cpa32.v \
                       $(PROJ_ROOT)/rtl/pe/sa_mac.v \
                       $(PROJ_ROOT)/rtl/pe/sa_pe.v \
                       $(PROJ_ROOT)/rtl/array/sa_in.v \
                       $(PROJ_ROOT)/rtl/array/sa_array.v \
                       $(PROJ_ROOT)/rtl/array/sa_top.v
export VERILOG_TOP_PARAMS = N $(SA_N) CPA_ARCH 1
export SDC_FILE           = $(PROJ_ROOT)/flow/nangate45/sa_top/constraint.sdc

# v1: 50 %. v2: 70 % (core area ~ -29 %; the design is not routing-limited, DRC 0 at 50 %)
export CORE_UTILIZATION ?= 70
export PLACE_DENSITY_LB_ADDON ?= 0.10
export TNS_END_PERCENT = 100
# Over-fix setup by 20 ps during repair_timing: the first 1.2 ns run closed at
# WNS -0.7 ps after routing (route parasitics differ from the estimate).
export SETUP_SLACK_MARGIN ?= 0.02
