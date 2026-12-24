# claudex — build, test, image, and install the claudex CLI.

SHELL := /bin/bash
.DEFAULT_GOAL := help
MAKEFLAGS += --no-print-directory

BIN?=claudex
INSTALL_DIR?=/usr/local/bin

.PHONY: help all build image clean install uninstall test test-unit test-integration rebuild-image docker-mac

help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "Usage: make <target> [VAR=value]\n\n"} /^[a-zA-Z0-9_-]+:.*##/ {printf "  \033[1;36m%-14s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@printf "\nCommon knobs:\n"
	@printf "  BIN=          binary name (default: claudex)\n"
	@printf "  INSTALL_DIR=  install location (default: /usr/local/bin)\n"

all: build image ## Build the binary and the Docker image

build: ## Build the CLI binary
	go mod tidy
	go build -o $(BIN) ./cmd/claudex

image: build ## Build/update the Docker image
	./$(BIN) build

test-unit: ## Run unit tests for library/CLI packages (skip root package)
	go test ./internal/... ./cmd/...

test-integration: ## Run integration tests (requires Docker and environment setup)
	go test -tags=integration ./...

test: ## Full test run, including root package
	go test ./...

rebuild-image: ## Force rebuild the Docker image without cache
	docker build --no-cache -t claudex .

install: build ## Install binary to system directory
	@echo "Installing $(BIN) to $(INSTALL_DIR)"
	@if [ -w "$(INSTALL_DIR)" ]; then \
		cp $(BIN) $(INSTALL_DIR)/; \
	else \
		sudo cp $(BIN) $(INSTALL_DIR)/; \
	fi
	@echo "✅ Installed $(BIN) to $(INSTALL_DIR)"

uninstall: ## Uninstall binary from system directory
	@echo "Removing $(BIN) from $(INSTALL_DIR)"
	@if [ -w "$(INSTALL_DIR)" ]; then \
		rm -f $(INSTALL_DIR)/$(BIN); \
	else \
		sudo rm -f $(INSTALL_DIR)/$(BIN); \
	fi
	@echo "✅ Removed $(BIN) from $(INSTALL_DIR)"

clean: ## Clean up build artifacts and remove the image
	rm -f $(BIN)
	docker rmi claudex 2>/dev/null || true

docker-mac: ## Symlink Docker CLI socket from Docker Desktop on macOS
	sudo ln -s ~/Library/Containers/com.docker.docker/Data/docker-cli.sock /var/run/docker.sock
