# routesplit configuration
# Copy this file or edit in place. Included by Makefile.

# BIRD next hop (interface name or IP)
NEXTHOP ?= eth0

# BIRD config directory
BIRD_DIR ?= /etc/bird

# Target IP for tunnel health check
HEALTH_TARGET ?= 1.1.1.1

# Health check: consecutive failures before disabling routes
HEALTH_FAIL_THRESHOLD ?= 3

# Cron: hour to run daily update (0-23)
UPDATE_HOUR ?= 4

# Install prefix (where scripts/configs are installed)
PREFIX ?= /opt/routesplit
