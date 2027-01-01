TOOLKIT = toolkit
PYTHON ?= python

# Selezione anni: vuoto = tutti gli anni configurati;
# "latest" = ultimo anno configurato per ogni dataset (unico esempio valido
# per il batch completo); una lista esplicita vale per tutte le config del
# batch e ogni anno deve esistere in ciascuna (per anni diversi per dataset:
# `make run/<slug> YEARS=...`).
# In CI arriva dal reusable (input `years` -> DCL_PIPELINE_YEARS).
YEARS ?= $(DCL_PIPELINE_YEARS)
STEP ?= all

# --- Dataset del repo -------------------------------------------------------
# datasets/  = dataset principali (una dir per dataset, ognuna con dataset.yml)
# support/   = anagrafiche/support (qui: ISTAT via external, nessun dataset.yml locale)
# I path relativi in dataset.yml sono risolti rispetto alla dir del file.
#
# Esclusione temporanea (issue #7): lod.aci.it è NXDOMAIN dal 2026-12-02.
# Vale per il run completo (run/run-all/check); run-batch, dispatch selettivo
# e `make run/<slug>` restano liberi per ritestare i 2 dataset quando la fonte
# torna. Rimuovere questa lista quando l'issue #7 è risolta.
EXCLUDE_DATASETS ?= aci-prime-iscrizioni-autovetture aci-radiazioni-classe-euro

DATASETS := $(shell find datasets -name dataset.yml 2>/dev/null | sort | \
  $(if $(strip $(EXCLUDE_DATASETS)),grep -v -F $(foreach d,$(EXCLUDE_DATASETS),-e datasets/$(d)/dataset.yml),cat))

DATASET_BATCH := .tmp/datasets.txt
CHECK_BATCH := .tmp/check.txt
YEAR_FLAG = $(if $(strip $(YEARS)),--years "$(strip $(YEARS))",)

config_for = $(firstword $(wildcard datasets/$(1)/dataset.yml))

.PHONY: check run run-all run-batch run-raw run-clean run-mart batch-all \
        run/% status/% registry registry-write test clean clean-runs help FORCE

$(DATASET_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(DATASETS) > $@

$(CHECK_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(DATASETS) > $@

check: $(CHECK_BATCH)
	@$(TOOLKIT) run preflight --batch $(CHECK_BATCH)

run: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step all $(YEAR_FLAG)

# Support: ISTAT è external (GCS) — nessun seed locale da eseguire.
run-all: run

run-batch:
	@if [ -s batch.txt ]; then \
		$(TOOLKIT) run --batch batch.txt --step $(STEP) $(YEAR_FLAG); \
	else \
		echo "Nessun dataset da processare"; \
	fi

batch-all:
	@printf '%s\n' $(DATASETS) > batch.txt
	@echo "📦 $$(grep -c . batch.txt) dataset in batch.txt"

# Fasi del batch: richiedono gli input del layer in locale
# (raw per clean, clean per mart).
run-raw: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step raw $(YEAR_FLAG)

run-clean: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step clean $(YEAR_FLAG)

run-mart: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step mart $(YEAR_FLAG)

run/% run-%:
	@cfg="$(call config_for,$*)"; \
	test -n "$$cfg" || { echo "❌ Dataset '$*' non trovato"; exit 1; }; \
	$(TOOLKIT) run --config "$$cfg" $(YEAR_FLAG)

status/% status-%:
	@cfg="$(call config_for,$*)"; \
	test -n "$$cfg" || { echo "❌ Dataset '$*' non trovato"; exit 1; }; \
	$(TOOLKIT) inspect runs --config "$$cfg"

clean:
	rm -rf out/data/_runs out/data/probe out/data/raw out/data/clean out/data/mart out/data/cross out/data/support .tmp/ batch.txt

clean-runs:
	rm -rf out/data/_runs/

registry:
	$(TOOLKIT) registry build --prefix aci

registry-write:
	$(TOOLKIT) registry build --prefix aci --write

test:
	$(PYTHON) -m pytest -q

FORCE:

help:
	@echo "open-aci — Makefile (toolkit)"
	@echo ""
	@echo "  make check                       preflight aggregato di tutte le config"
	@echo "  make run-all | run               batch completo (RAW → CLEAN → MART)"
	@echo "  make run-raw|run-clean|run-mart  batch su un solo layer (input in locale)"
	@echo "  make run/<slug>                  pipeline di un dataset (es. run/aci-parco-comune)"
	@echo "  make status/<slug>               ultimo run e stato di un dataset"
	@echo "  make batch-all + run-batch       esecuzione selettiva da batch.txt"
	@echo "  make test                        pytest"
	@echo "  make registry | registry-write   catalogo artifact"
	@echo "  make clean | clean-runs          pulizia output / run record"
	@echo ""
	@echo "Variabili: YEARS=latest (oppure lista valida per tutto il batch)  STEP=all|raw|clean|mart (run-batch)"
