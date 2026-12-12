# Project entry points. Run on the EDA VM, normally through scripts/vm.sh:
#
#   scripts/vm.sh make sim   BENCH=mac_ref WAVES=1 TAG=08_参考MAC流程测试
#   scripts/vm.sh make pnr   DESIGN=mac_ref PLATFORM=nangate45 TAG=08_参考MAC流程测试
#   scripts/vm.sh make index
#
# Evidence (logs, screenshots, reports, layout images) goes to outputs/evidence/$(TAG)/.

SHELL  := /bin/bash
ROOT   := $(abspath .)
PY     := /opt/eda-open/python-env-20261204/bin/python3
PLOTPY := env PYTHONPATH=$(ROOT)/.pylib $(PY)
export PATH := $(ROOT)/scripts/bin:$(PATH)
EVID   := outputs/evidence

TAG      ?= scratch
BENCH    ?= mac_ref
SIM      ?= icarus
PLATFORM ?= nangate45
DESIGN   ?= mac_ref
VARIANT  ?= base

.PHONY: sim vtb gen pnr index model-test clean-sim

# regenerate the structural arithmetic (Dadda trees, prefix adders) + statistics
gen:
	@mkdir -p $(EVID)/$(TAG)
	$(PY) scripts/gen/gen_arith.py | tee $(EVID)/$(TAG)/gen_arith.log
	cp -f rtl/pe/gen/gen_stats.json $(EVID)/$(TAG)/

# self-checking Verilog testbench under Verilator: make vtb TB=tb_mac_exhaustive TAG=...
vtb:
	tb/unit/run_vtb.sh $(TB) $(EVID)/$(TAG)/$(TB).log
	$(PLOTPY) scripts/log2png.py $(EVID)/$(TAG)/$(TB).log $(EVID)/$(TAG)/$(TB).png --title "Verilator: $(TB)"

model-test:
	$(PY) model/golden.py

sim:
	@mkdir -p $(EVID)/$(TAG)/仿真日志与波形
	set -o pipefail; $(PY) tb/run.py $(BENCH) --sim $(SIM) $(if $(WAVES),--waves) \
	    $(if $(TESTCASE),--testcase $(TESTCASE)) $(foreach p,$(PLUSARGS),--plusarg $(p)) \
	    2>&1 | tee $(EVID)/$(TAG)/仿真日志与波形/$(BENCH)$(SUFFIX)_sim.log
	$(PLOTPY) scripts/log2png.py $(EVID)/$(TAG)/仿真日志与波形/$(BENCH)$(SUFFIX)_sim.log \
	    $(EVID)/$(TAG)/仿真日志与波形/$(BENCH)$(SUFFIX)_sim_log.png --title "cocotb simulation: $(BENCH)$(SUFFIX) ($(SIM))" \
	    --from "Running tests|running .*test" --max-lines 60
ifdef WAVES
	$(PLOTPY) scripts/wave2png.py build/sim/$(BENCH) $(EVID)/$(TAG)/仿真日志与波形 --top $(BENCH)
endif

pnr: PNR_DIR = $(shell python3 scripts/evidence_paths.py "$(PLATFORM)" "$(DESIGN)" "$(VARIANT)")
pnr:
	@test -n "$(PNR_DIR)"
	@mkdir -p build/orfs
	cd build/orfs && set -o pipefail && orfs-make \
	    DESIGN_CONFIG=$(ROOT)/flow/$(PLATFORM)/$(DESIGN)/config.mk FLOW_VARIANT=$(VARIANT) $(ORFS_ARGS) \
	    2>&1 | tee $(ROOT)/build/orfs/$(PLATFORM)_$(DESIGN)_$(VARIANT).log
	scripts/collect_orfs.sh $(ROOT)/build/orfs $(PLATFORM) $(DESIGN) $(VARIANT) \
	    $(EVID)/$(TAG)/$(PNR_DIR)
	cp -f build/orfs/$(PLATFORM)_$(DESIGN)_$(VARIANT).log $(EVID)/$(TAG)/$(PNR_DIR)/运行日志/orfs_console.log

index:
	$(PY) scripts/evidence_index.py

clean-sim:
	rm -rf build/sim
