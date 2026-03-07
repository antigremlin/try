# Makefile for try - Fresh directories for every vibe

SHELL       := /bin/bash
RUBY        := ruby
LOCAL_DIR   := $(HOME)/.local
GLOBAL_DIR  := /usr/local

# Default target
.PHONY: help
help: ## Show this help message
	@echo "try - Fresh directories for every vibe"
	@echo ""
	@echo "Available targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

.PHONY: test
test: ## Run all tests (unit + spec)
	rake test

.PHONY: test-unit
test-unit: ## Run Minitest unit tests only
	rake unit

.PHONY: test-spec
test-spec: ## Run shell spec compliance tests only
	bash spec/tests/runner.sh ./try.rb

.PHONY: lint
lint: ## Check Ruby syntax for all source files
	@echo "Checking Ruby syntax..."
	@$(RUBY) -c try.rb
	@for file in lib/*.rb test/*.rb; do \
		echo "Checking $$file..."; \
		$(RUBY) -c "$$file"; \
	done

# try.rb uses require_relative 'lib/tui' and 'lib/fuzzy', so the installed
# layout must be:  <prefix>/lib/try/try.rb  +  <prefix>/lib/try/lib/{tui,fuzzy}.rb
# bin/try (from the source tree) resolves '../try.rb' relative to *its own* location,
# which is correct for gem installs but breaks for manual prefix installs.
# We generate a simple shell wrapper instead.

.PHONY: install
install: ## Install to ~/.local/ (lib/try/ + bin/try)
	@echo "Installing try to $(LOCAL_DIR)..."
	@mkdir -p $(LOCAL_DIR)/lib/try/lib $(LOCAL_DIR)/bin
	@cp try.rb $(LOCAL_DIR)/lib/try/
	@cp lib/tui.rb lib/fuzzy.rb $(LOCAL_DIR)/lib/try/lib/
	@printf '#!/bin/sh\nexec ruby $(LOCAL_DIR)/lib/try/try.rb "$$@"\n' \
		> $(LOCAL_DIR)/bin/try
	@chmod +x $(LOCAL_DIR)/bin/try
	@echo "Installed. Add to your shell:"
	@echo "  eval \"\$$($(LOCAL_DIR)/bin/try init ~/src/tries)\""

.PHONY: install-global
install-global: ## Install to /usr/local/ (requires sudo)
	@echo "Installing try to $(GLOBAL_DIR)..."
	@sudo mkdir -p $(GLOBAL_DIR)/lib/try/lib
	@sudo cp try.rb $(GLOBAL_DIR)/lib/try/
	@sudo cp lib/tui.rb lib/fuzzy.rb $(GLOBAL_DIR)/lib/try/lib/
	@printf '#!/bin/sh\nexec ruby $(GLOBAL_DIR)/lib/try/try.rb "$$@"\n' \
		| sudo tee $(GLOBAL_DIR)/bin/try > /dev/null
	@sudo chmod +x $(GLOBAL_DIR)/bin/try
	@echo "Installed globally. Add to your shell:"
	@echo "  eval \"\$$(try init ~/src/tries)\""

.PHONY: demo
demo: ## Show example commands
	@echo "try - Example commands:"
	@echo ""
	@echo "Basic usage:"
	@echo "  ./try.rb --help                                   # Show help"
	@echo "  ./try.rb init ~/src/tries                         # Generate shell integration"
	@echo ""
	@echo "Interactive selector:"
	@echo "  ./try.rb                                          # Open selector"
	@echo "  ./try.rb project                                  # Selector with initial filter"
	@echo ""
	@echo "Clone repositories:"
	@echo "  ./try.rb clone https://github.com/user/repo.git"
	@echo "  ./try.rb clone git@github.com:user/repo.git my-fork"
	@echo ""
	@echo "Worktrees:"
	@echo "  ./try.rb worktree dir                             # From current repo"
	@echo "  ./try.rb worktree ~/path/to/repo my-branch        # From specific repo"

.PHONY: version
version: ## Show version information
	@echo "try $$($(RUBY) -e "puts File.read('VERSION').strip")"
	@echo "Ruby: $$($(RUBY) --version)"

.PHONY: clean
clean: ## Clean up temporary files
	@find . -name "*.tmp" -delete
	@find . -name "*~" -delete

.PHONY: check-deps
check-deps: ## Check for required dependencies
	@echo "Checking dependencies..."
	@command -v $(RUBY) >/dev/null 2>&1 || { echo "Ruby is required but not installed"; exit 1; }
	@echo "✓ Ruby: $$($(RUBY) --version)"
	@command -v git >/dev/null 2>&1 || { echo "Git is required but not installed"; exit 1; }
	@echo "✓ Git: $$(git --version)"
	@echo "Dependencies OK"

.PHONY: dev-setup
dev-setup: check-deps ## Check dependencies and show next steps
	@echo ""
	@echo "Run tests:  make test"
	@echo "Install:    make install"

.PHONY: all
all: lint test ## Run lint and all tests

# Shortcuts
.PHONY: t l i
t: test        ## Shortcut for test
l: lint        ## Shortcut for lint
i: install     ## Shortcut for install
