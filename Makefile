# Project entry points. Run on the EDA VM, normally through scripts/vm.sh:
#
#   scripts/vm.sh make sim   BENCH=mac_ref WAVES=1 TAG=s0-smoke
#   scripts/vm.sh make pnr   DESIGN=mac_ref PLATFORM=nangate45 TAG=s0-smoke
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

.PHONY: sim pnr index model-test clean-sim

model-test:
	$(PY) model/golden.py

sim:
	@mkdir -p $(EVID)/$(TAG)/sim
	set -o pipefail; $(PY) tb/run.py $(BENCH) --sim $(SIM) $(if $(WAVES),--waves) \
	    2>&1 | tee $(EVID)/$(TAG)/sim/$(BENCH)_sim.log
	$(PLOTPY) scripts/log2png.py $(EVID)/$(TAG)/sim/$(BENCH)_sim.log \
	    $(EVID)/$(TAG)/sim/$(BENCH)_sim_log.png --title "cocotb simulation: $(BENCH) ($(SIM))" \
	    --from "Running tests|running .*test" --max-lines 60
ifdef WAVES
	$(PLOTPY) scripts/wave2png.py build/sim/$(BENCH) $(EVID)/$(TAG)/sim --top $(BENCH)
endif

pnr:
	@mkdir -p build/orfs
	cd build/orfs && set -o pipefail && orfs-make \
	    DESIGN_CONFIG=$(ROOT)/flow/$(PLATFORM)/$(DESIGN)/config.mk FLOW_VARIANT=$(VARIANT) $(ORFS_ARGS) \
	    2>&1 | tee $(ROOT)/build/orfs/$(PLATFORM)_$(DESIGN)_$(VARIANT).log
	scripts/collect_orfs.sh $(ROOT)/build/orfs $(PLATFORM) $(DESIGN) $(VARIANT) \
	    $(EVID)/$(TAG)/pnr_$(PLATFORM)_$(DESIGN)_$(VARIANT)
	cp -f build/orfs/$(PLATFORM)_$(DESIGN)_$(VARIANT).log $(EVID)/$(TAG)/pnr_$(PLATFORM)_$(DESIGN)_$(VARIANT)/logs/orfs_console.log

index:
	$(PY) scripts/evidence_index.py

clean-sim:
	rm -rf build/sim
