include config.mk

OUTDIR     ?= .
SCRIPT_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

.PHONY: help generate update install uninstall dry-run health-check

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

generate: ## Generate route files locally
	python3 $(SCRIPT_DIR)produce.py --next $(NEXTHOP) --output-dir $(OUTDIR)

dry-run: ## Generate to temp dir and show stats (no system changes)
	@tmpdir=$$(mktemp -d) && \
	python3 $(SCRIPT_DIR)produce.py --next $(NEXTHOP) --output-dir $$tmpdir && \
	echo "" && \
	echo "IPv4: $$(wc -l < $$tmpdir/routes4.conf) lines" && \
	echo "IPv6: $$(wc -l < $$tmpdir/routes6.conf) lines" && \
	echo "Files in $$tmpdir/" 

update: generate ## Generate + deploy to BIRD + reload
	cp $(OUTDIR)/routes4.conf $(BIRD_DIR)/routes4.conf
	cp $(OUTDIR)/routes6.conf $(BIRD_DIR)/routes6.conf
	birdc configure
	@echo "Routes updated and BIRD reconfigured."

install: ## Install scripts, cron job, and generate initial routes
	@echo "Installing routesplit to $(PREFIX)..."
	mkdir -p $(PREFIX)
	cp produce.py $(PREFIX)/produce.py
	cp health-check.sh $(PREFIX)/health-check.sh
	chmod +x $(PREFIX)/health-check.sh
	cp config.mk $(PREFIX)/config.mk
	cp Makefile $(PREFIX)/Makefile
	@echo "Setting up cron..."
	@printf '# routesplit - auto-update routes daily\n' > /etc/cron.d/routesplit
	@printf '$(UPDATE_HOUR) 0 * * * root cd $(PREFIX) && make update >> /var/log/routesplit.log 2>&1\n' >> /etc/cron.d/routesplit
	@printf '\n# routesplit - tunnel health check\n' >> /etc/cron.d/routesplit
	@printf '* * * * * root $(PREFIX)/health-check.sh $(HEALTH_TARGET) $(HEALTH_FAIL_THRESHOLD)\n' >> /etc/cron.d/routesplit
	@printf '* * * * * root sleep 30 && $(PREFIX)/health-check.sh $(HEALTH_TARGET) $(HEALTH_FAIL_THRESHOLD)\n' >> /etc/cron.d/routesplit
	@echo "Generating initial routes..."
	cd $(PREFIX) && make update
	@echo ""
	@echo "Installation complete."
	@echo "  Scripts:  $(PREFIX)/"
	@echo "  Cron:     /etc/cron.d/routesplit"
	@echo "  Logs:     /var/log/routesplit.log"

uninstall: ## Remove cron job and installed files
	rm -f /etc/cron.d/routesplit
	rm -rf $(PREFIX)
	@echo "Uninstalled. BIRD config files in $(BIRD_DIR) left intact."

health-check: ## Run health check once (manual)
	$(SCRIPT_DIR)health-check.sh $(HEALTH_TARGET) $(HEALTH_FAIL_THRESHOLD)
