# Makefile for updating XKCP headers
# 
# This Makefile automates the process of:
# 1. Generating config.h from XKCP build system
# 2. Copying header files from XKCP to extra/ directory
#
# Usage:
#   make update-headers    - Update all headers (default target)
#   make config.h          - Generate only config.h
#   make clean-headers     - Remove generated/copied headers
#   make update-xkcp       - Update XKCP submodule first, then headers

# Paths
XKCP_DIR := Sources/CIo/XKCP
EXTRA_DIR := Sources/CIo/extra
XKCP_BUILD_DIR := $(XKCP_DIR)/bin/.build/compact/libXKCP.a
XKCP_CONFIG := $(XKCP_BUILD_DIR)/config.h

# XKCP target to use (matches Package.swift: compact)
XKCP_TARGET := compact

# Header file mapping: header name -> source path (relative to XKCP_DIR)
HEADER_MAP := \
	align.h:lib/common/align.h \
	brg_endian.h:lib/common/brg_endian.h \
	KeccakHash.h:lib/high/Keccak/FIPS202/KeccakHash.h \
	KeccakP-1600-SnP.h:lib/low/KeccakP-1600/compact/KeccakP-1600-SnP.h \
	KeccakSponge.h:lib/high/Keccak/KeccakSponge.h \
	SimpleFIPS202.h:lib/high/Keccak/FIPS202/SimpleFIPS202.h \
	SnP-common.h:lib/common/SnP-common.h \
	SnP-Relaned.h:lib/low/common/SnP-Relaned.h \
	Xoodoo-plain.h:lib/low/Xoodoo/plain/Xoodoo-plain.h \
	Xoodoo-SnP.h:lib/low/Xoodoo/plain/SnP/Xoodoo-SnP.h \
	Xoodoo.h:lib/low/Xoodoo/Xoodoo.h \
	Xoodyak-parameters.h:lib/high/Xoodyak/Xoodyak-parameters.h

# Extract header names for clean target
HEADERS := $(foreach map,$(HEADER_MAP),$(firstword $(subst :, ,$(map))))

# Generated header (config.h comes from build)
EXTRA_CONFIG := $(EXTRA_DIR)/config.h

# All extra header files
EXTRA_HEADERS := $(addprefix $(EXTRA_DIR)/, $(HEADERS)) $(EXTRA_CONFIG)

.PHONY: all update-headers config.h clean-headers update-xkcp pull-xkcp check-xkcp verify-paths help

# Default target
all: update-headers

help:
	@echo "XKCP Header Update Makefile"
	@echo ""
	@echo "Targets:"
	@echo "  make update-headers  - Update all headers (default)"
	@echo "  make config.h        - Generate only config.h"
	@echo "  make clean-headers   - Remove all headers from extra/"
	@echo "  make update-xkcp     - Update submodule to referenced commit, then headers"
	@echo "  make pull-xkcp       - Pull latest from XKCP remote, then headers"
	@echo "  make check-xkcp      - Verify XKCP submodule exists"
	@echo "  make verify-paths    - Verify all header paths exist"
	@echo ""

# Main target: update all headers
# Note: verify-paths is not a prerequisite to avoid slowing down normal updates
# Run 'make verify-paths' manually after XKCP updates to check for path changes
update-headers: check-xkcp $(EXTRA_HEADERS)
	@echo "✓ All headers updated successfully"

# Generate config.h by building XKCP target
# Use .pack target for faster generation (doesn't compile, just generates files)
# Only rebuild if config.h doesn't exist
$(XKCP_CONFIG): check-xkcp
	@if [ ! -f $(XKCP_CONFIG) ]; then \
		echo "Generating config.h..."; \
		cd $(XKCP_DIR) && $(MAKE) $(XKCP_TARGET)/libXKCP.a.pack; \
		if [ ! -f $(XKCP_CONFIG) ]; then \
			echo "Error: config.h not generated. Trying full build..."; \
			cd $(XKCP_DIR) && $(MAKE) $(XKCP_TARGET)/libXKCP.a || exit 1; \
		fi \
	else \
		echo "config.h already exists, skipping generation"; \
	fi

# Copy generated config.h (only if source is newer or destination doesn't exist)
$(EXTRA_CONFIG): $(XKCP_CONFIG)
	@if [ ! -f $(EXTRA_CONFIG) ] || [ $(XKCP_CONFIG) -nt $(EXTRA_CONFIG) ]; then \
		echo "Copying config.h..."; \
		mkdir -p $(EXTRA_DIR); \
		cp $(XKCP_CONFIG) $(EXTRA_CONFIG); \
		echo "✓ config.h updated"; \
	else \
		echo "config.h is up to date"; \
	fi

# Dynamically generate rules for copying static headers
# This uses eval to create a rule for each header in HEADER_MAP
# Format: header.h:path/to/source.h -> header name and full source path
define COPY_HEADER_RULE
$$(EXTRA_DIR)/$(1): $$(XKCP_DIR)/$(2) | check-xkcp
	@echo "Copying $(1)..."
	@mkdir -p $$(EXTRA_DIR)
	@cp $$< $$@
	@echo "✓ $(1) updated"
endef

# Helper functions to parse HEADER_MAP entries (format: header.h:path/to/source.h)
header_name = $(firstword $(subst :, ,$(1)))
source_path = $(patsubst $(call header_name,$(1)):%,%,$(1))

$(foreach map,$(HEADER_MAP),\
	$(eval $(call COPY_HEADER_RULE,$(call header_name,$(map)),$(call source_path,$(map)))) \
)

# Target to generate only config.h
config.h: $(EXTRA_CONFIG)

# Clean all headers from extra directory
clean-headers:
	@echo "Cleaning headers from $(EXTRA_DIR)..."
	@rm -f $(EXTRA_HEADERS)
	@echo "✓ Headers cleaned"

# Update XKCP submodule to the commit referenced by parent repo, then update headers
update-xkcp:
	@echo "Updating XKCP submodule to referenced commit..."
	@git submodule update --init --recursive Sources/CIo/XKCP
	@echo "✓ Submodule updated"
	@$(MAKE) update-headers

# Pull latest changes from XKCP remote, then update headers
pull-xkcp:
	@echo "Pulling latest XKCP from remote..."
	@if [ ! -d $(XKCP_DIR) ]; then \
		echo "Initializing XKCP submodule..."; \
		git submodule update --init --recursive Sources/CIo/XKCP; \
	fi
	@cd $(XKCP_DIR) && \
		BRANCH=$$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "master"); \
		echo "Current branch: $$BRANCH"; \
		git fetch origin && \
		git pull origin $$BRANCH
	@echo "✓ XKCP pulled from remote"
	@$(MAKE) update-headers

# Verify XKCP submodule exists
check-xkcp:
	@if [ ! -d $(XKCP_DIR) ]; then \
		echo "Error: XKCP submodule not found at $(XKCP_DIR)"; \
		echo "Run: git submodule update --init --recursive"; \
		exit 1; \
	fi
	@if [ ! -f $(XKCP_DIR)/Makefile.build ]; then \
		echo "Error: XKCP Makefile.build not found"; \
		echo "XKCP submodule may not be properly initialized"; \
		exit 1; \
	fi

# Verify all header paths exist (helps catch path changes after XKCP updates)
verify-paths: check-xkcp
	@echo "Verifying header paths..."
	@ERRORS=0; \
	for map in $(HEADER_MAP); do \
		HEADER=$${map%%:*}; \
		PATH=$${map#*:}; \
		FULLPATH="$(XKCP_DIR)/$$PATH"; \
		if [ ! -f "$$FULLPATH" ]; then \
			echo "❌ ERROR: $$HEADER -> $$PATH (not found)"; \
			echo "   Looking for: $$FULLPATH"; \
			echo "   Found alternatives:"; \
			for alt in $$(find $(XKCP_DIR)/lib -name "$$HEADER" 2>/dev/null); do \
				echo "     $$alt"; \
			done; \
			if [ -z "$$(find $(XKCP_DIR)/lib -name "$$HEADER" 2>/dev/null | head -1)" ]; then \
				echo "     (none found)"; \
			fi; \
			ERRORS=$$((ERRORS + 1)); \
		else \
			echo "✓ $$HEADER -> $$PATH"; \
		fi; \
	done; \
	if [ $$ERRORS -gt 0 ]; then \
		echo ""; \
		echo "Found $$ERRORS path error(s). Update HEADER_MAP in Makefile."; \
		exit 1; \
	else \
		echo ""; \
		echo "✓ All header paths are valid"; \
	fi

