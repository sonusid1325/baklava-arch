.PHONY: init installer iso vm clean version tag help

# ─── Configuration ────────────────────────────────────────────────────────────
VERSION      := $(shell cat VERSION 2>/dev/null || echo "dev")
BAKLAVA_DIR  := $(CURDIR)/baklava
INSTALLER_DIR := $(CURDIR)/linux_insatller
INSTALLER_BIN := $(BAKLAVA_DIR)/airootfs/usr/local/bin/baklava-installer
ISO_DIR      := $(BAKLAVA_DIR)/out
ISO_GLOB     := $(ISO_DIR)/baklava-*.iso

GITHUB_REPO  ?= sonusid1325/baklava-arch
REPO_TAG     ?= baklava-repo
REPO_DIR     := $(CURDIR)/baklava-repo

# ─── Default ──────────────────────────────────────────────────────────────────
help: ## Show this help
	@echo "Baklava Linux — Build System (v$(VERSION))"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'
	@echo ""

# ─── Submodules ───────────────────────────────────────────────────────────────
init: ## Initialize / update git submodules
	git submodule update --init --recursive

# ─── Installer ────────────────────────────────────────────────────────────────
installer: ## Build the Go TUI installer
	@echo "==> Building installer ($(INSTALLER_DIR))..."
	@mkdir -p $(dir $(INSTALLER_BIN))
	cd $(INSTALLER_DIR) && go build -buildvcs=false -o $(INSTALLER_BIN) .
	@echo "==> Installer built: $(INSTALLER_BIN)"

# ─── Download prebuilt packages ──────────────────────────────────────────────
download-repo: ## Download baklava-repo packages from GitHub Releases
	@echo "==> Downloading baklava-repo from GitHub Releases..."
	@mkdir -p $(REPO_DIR)
	@if command -v gh >/dev/null 2>&1; then \
		gh release download $(REPO_TAG) --dir $(REPO_DIR) --repo $(GITHUB_REPO) --clobber \
			&& echo "==> Downloaded packages to $(REPO_DIR)" \
			|| echo "==> WARNING: Could not download baklava-repo (release may not exist yet)"; \
	else \
		echo "==> WARNING: gh CLI not installed, skipping repo download"; \
		echo "    Install with: sudo pacman -S github-cli"; \
	fi

# ─── ISO ──────────────────────────────────────────────────────────────────────
iso: installer ## Build the full ISO image (requires sudo)
	@echo "==> Building Baklava Linux ISO v$(VERSION)..."
	$(MAKE) -C $(BAKLAVA_DIR) iso
	@echo ""
	@echo "==> ISO built successfully!"
	@ls -lh $(ISO_GLOB) 2>/dev/null || echo "    (no ISO found in $(ISO_DIR))"

# ─── VM ───────────────────────────────────────────────────────────────────────
vm: ## Boot the latest ISO in QEMU
	@if [ ! -f run_vm.sh ]; then echo "ERROR: run_vm.sh not found"; exit 1; fi
	bash $(CURDIR)/run_vm.sh

# ─── Checksums ────────────────────────────────────────────────────────────────
checksum: ## Generate SHA256 checksums for built ISOs
	@cd $(ISO_DIR) && sha256sum *.iso > SHA256SUMS 2>/dev/null \
		&& echo "==> SHA256SUMS written to $(ISO_DIR)/SHA256SUMS" \
		|| echo "==> No ISO files found to checksum"

# ─── Clean ────────────────────────────────────────────────────────────────────
clean: ## Remove all build artifacts
	$(MAKE) -C $(BAKLAVA_DIR) clean
	@echo "==> Cleaned build artifacts"

# ─── Version ──────────────────────────────────────────────────────────────────
version: ## Print current version
	@echo "$(VERSION)"

# ─── Tag & Release ────────────────────────────────────────────────────────────
tag: ## Create git tag from VERSION and push
	@echo "==> Tagging v$(VERSION)..."
	git tag -a "v$(VERSION)" -m "Release v$(VERSION)"
	git push origin "v$(VERSION)"
	@echo "==> Pushed tag v$(VERSION) — GitHub Actions will create the release"
