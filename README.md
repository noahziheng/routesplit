# routesplit

Generate non-domestic (non-CN) IP route tables for [BIRD](https://bird.network.cz/), and distribute them to your network via OSPF/BGP for policy-based routing.

## Features

- Fetches CN IP prefixes from [china-operator-ip](https://github.com/gaoyifan/china-operator-ip) (BGP/ASN-based, daily updated)
- Computes complement routes (non-CN) via set subtraction
- Outputs BIRD static route configuration files (IPv4 + IPv6)
- Tunnel health check with automatic route withdrawal
- Cron-based auto-update

## Requirements

- Python 3.9+ (stdlib only, no dependencies)
- BIRD 2.x
- curl
- GNU Make

## Quick Start

```bash
# Generate route files locally (dry run)
make generate

# Install to target system (copies configs, sets up cron)
make install

# Manual update (generate + reload BIRD)
make update
```

## Configuration

Edit `config.mk` to customize:

- `NEXTHOP` — BIRD next hop interface (default: `eth0`)
- `BIRD_DIR` — BIRD config directory (default: `/etc/bird`)
- `HEALTH_TARGET` — IP to ping for tunnel health check (default: `1.1.1.1`)
- `HEALTH_INTERVAL` — Health check interval in seconds (default: `30`)
- `UPDATE_HOUR` — Cron hour for daily update (default: `4`)

## How It Works

1. Downloads CN IPv4/IPv6 prefix lists (sourced from live BGP data)
2. Subtracts CN + reserved ranges from the full address space
3. Writes the remaining (non-CN) prefixes as BIRD static routes
4. BIRD redistributes these into OSPF/BGP to your gateway router
5. Health check monitors tunnel reachability; disables routes on failure

## Project Structure

```
├── config.mk          # User configuration
├── Makefile            # Build/install/update targets
├── produce.py          # Route generation script
├── health-check.sh     # Tunnel health monitor
├── bird.conf.example   # Example BIRD configuration
└── cron.d/routesplit   # Cron job template
```

## License

MIT
