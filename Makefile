DOCKER ?= /usr/local/bin/docker
DITA_IMAGE ?= ghcr.io/dita-ot/dita-ot:4.4.1
DITA_TOOLS ?= ../dita-validation-tools
PROJECT_ROOT := $(CURDIR)
CONTENT_ROOT := src
DITA_MAP ?= src/5/5-0/ocp-5-0-navigation.ditamap
NETWORKING_MAP ?= src/5/5-0/networking/ocp-5-0-networking.ditamap
BUILD_DIR ?= build
PREVIEW_DIR ?= $(BUILD_DIR)/html5
PORT ?= 8000
VALIDATION_FIXES_DIR := validation-fixes
VALIDATION_FIXES := $(sort $(wildcard $(VALIDATION_FIXES_DIR)/*.patch))

.PHONY: help build preview validate apply-validation-fixes unapply-validation-fixes validate-networking

help:
	@echo "make build                 Build HTML5 with DITA-OT in Docker"
	@echo "make preview               Build, then serve at http://localhost:$(PORT)"
	@echo "make validate              Validate the main map and its referenced content"
	@echo "make build DITA_MAP=path   Build a different map"
	@echo "make preview PORT=8080     Preview on a different port"

# Build the selected map using the same pinned DITA-OT image as the AEM project.
# compose.yaml mounts this repository at /workspace and writes preview output to
# build/html5, which is intentionally ignored by Git.
build:
	DITA_MAP="$(DITA_MAP)" BUILD_DIR="$(BUILD_DIR)" DITA_IMAGE="$(DITA_IMAGE)" $(DOCKER) compose run --rm dita

preview: build
	@echo "Previewing $(PREVIEW_DIR) at http://localhost:$(PORT)"
	@echo "Press Ctrl-C to stop. Run 'make build' again after editing DITA files."
	python3 -m http.server "$(PORT)" --directory "$(PREVIEW_DIR)"

validate:
	$(DITA_TOOLS)/bin/dita-validate \
	  --project-root $(PROJECT_ROOT) \
	  --content-root $(CONTENT_ROOT) \
	  --map $(DITA_MAP)

.PHONY: apply-validation-fixes unapply-validation-fixes validate-networking

apply-validation-fixes:
	@set -eu; \
	for patch_file in $(VALIDATION_FIXES); do \
	  if patch --dry-run --forward --batch -p1 < "$$patch_file" >/dev/null 2>&1; then \
	    echo "Applying $$patch_file"; \
	    patch --forward --batch -p1 < "$$patch_file"; \
	  elif patch --dry-run --reverse --batch -p1 < "$$patch_file" >/dev/null 2>&1; then \
	    echo "Already applied: $$patch_file"; \
	  else \
	    echo "Cannot apply or identify the state of $$patch_file" >&2; \
	    exit 1; \
	  fi; \
	done

unapply-validation-fixes:
	@set -eu; \
	for patch_file in $$(printf '%s\n' $(VALIDATION_FIXES) | sort -r); do \
	  if patch --dry-run --forward --batch -p1 < "$$patch_file" >/dev/null 2>&1; then \
	    echo "Already unapplied: $$patch_file"; \
	  elif patch --dry-run --reverse --batch -p1 < "$$patch_file" >/dev/null 2>&1; then \
	    echo "Unapplying $$patch_file"; \
	    patch --reverse --batch -p1 < "$$patch_file"; \
	  else \
	    echo "Cannot unapply or identify the state of $$patch_file" >&2; \
	    exit 1; \
	  fi; \
	done

validate-networking:
	@set -eu; \
	trap '$(MAKE) unapply-validation-fixes' EXIT INT TERM; \
	$(MAKE) apply-validation-fixes; \
	$(DITA_TOOLS)/bin/dita-validate \
	  --project-root $(PROJECT_ROOT) \
	  --content-root $(CONTENT_ROOT) \
	  --map $(NETWORKING_MAP) \
	  --scope src/5/5-0/networking
