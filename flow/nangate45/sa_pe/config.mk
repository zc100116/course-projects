# ORFS config: one PE (sa_pe), synthesis only - used to prove the ORFS synthesis
# recipe (same settings as the array) equivalent to the RTL, see formal/.
PROJ_ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST)))/../../..)

export DESIGN_NAME     = sa_pe
export DESIGN_NICKNAME = sa_pe
export PLATFORM        = nangate45

export VERILOG_FILES = $(PROJ_ROOT)/rtl/pe/sa_cells.v \
                       $(PROJ_ROOT)/rtl/pe/sa_booth9.v \
                       $(PROJ_ROOT)/rtl/pe/gen/sa_tree_mac.v \
                       $(PROJ_ROOT)/rtl/pe/gen/sa_cpa32.v \
                       $(PROJ_ROOT)/rtl/pe/sa_mac.v \
                       $(PROJ_ROOT)/rtl/pe/sa_pe.v
export VERILOG_TOP_PARAMS = CPA_ARCH 1
export SDC_FILE           = $(PROJ_ROOT)/flow/nangate45/sa_pe/constraint.sdc
export CORE_UTILIZATION  ?= 50
