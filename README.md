# VPS Safe APT Upgrade Tools

Production-safe Bash utilities for managing APT upgrades on Ubuntu/Debian VPS servers.

These scripts are designed for:

- Production VPS environments
- Multi-server infrastructures
- Docker-hosting VPS nodes
- Secure SSH/VPN-managed systems
- Controlled and auditable upgrades

The goal is to provide a safer alternative to blind `apt upgrade -y` usage.

---

# Included Scripts

| Script | Purpose |
|---|---|
| `vps-apt-manager.sh` | Interactive production-safe VPS upgrade manager |
| `apt-safe.sh` | Lightweight APT inspection and upgrade utility |

---

# Features

## Safe By Default

- Dry-run support
- Interactive confirmation prompts
- Reboot approval required
- Logging enabled
- Docker awareness
- Upgrade visibility before execution

---

# Requirements

## Supported Systems

- Ubuntu 20.04+
- Ubuntu 22.04+
- Debian 11+
- Debian 12+

---

## Required Packages

The scripts rely on standard Linux utilities usually already installed.

### Verify Required Commands

```bash
command -v apt
command -v apt-get
command -v dpkg
command -v systemctl
```

---

## Optional Packages

### `unattended-upgrades`

Used for optional security-only upgrade operations.

Check if installed:

```bash
dpkg -l | grep unattended-upgrades
```

Install if needed:

```bash
sudo apt install unattended-upgrades
```

> NOTE:
> `unattended-upgrades` is OPTIONAL.
> The scripts still function without it.

---

## Docker Support (Optional)

If Docker exists on the VPS, the scripts will detect and inspect containers.

Verify Docker:

```bash
docker --version
```

---

# Script 1 — `vps-apt-manager.sh`

## Description

Primary production-safe VPS upgrade manager.

Designed for:
- Manual maintenance windows
- SSH administration
- Production servers
- Docker-hosting VPS nodes

This script focuses on:
- Visibility
- Safety
- Upgrade confirmation
- Reboot awareness
- Docker runtime validation

---

# Installation

Make executable:

```bash
chmod +x vps-apt-manager.sh
```

Run:

```bash
./vps-apt-manager.sh help
```

---

# Commands

## Show Help

```bash
./vps-apt-manager.sh help
```

Displays available commands and usage examples.

---

## Check Upgradable Packages

```bash
./vps-apt-manager.sh status
```

Performs:
- `apt update`
- Lists available upgrades

Useful before maintenance windows.

---

## Simulate Upgrade (Recommended)

```bash
./vps-apt-manager.sh dry-run
```

Safely simulates upgrades WITHOUT modifying the system.

Recommended before every production upgrade.

---

## Check Security Updates

```bash
./vps-apt-manager.sh security
```

Attempts to identify security-related updates.

> NOTE:
> APT security detection is heuristic-based and may vary by repository configuration.

---

## Run Full Upgrade

```bash
./vps-apt-manager.sh upgrade
```

Performs:

1. Package index update
2. Displays upgradable packages
3. Asks for confirmation
4. Runs upgrade
5. Cleanup (`autoremove`, `autoclean`)
6. Reboot check
7. Docker health check

---

## Check Reboot Requirement

```bash
./vps-apt-manager.sh reboot-check
```

Checks if the VPS requires reboot after upgrades.

Example:

```text
⚠ REBOOT REQUIRED
linux-image-6.x.x
```

The script will ASK before rebooting.

No automatic reboot occurs.

---

## Docker Health Check

```bash
./vps-apt-manager.sh docker-check
```

Displays:
- Docker version
- Running containers
- Container status summary

This script DOES NOT:
- restart containers
- redeploy services
- modify Docker configs

It only validates runtime visibility.

---

# Logging

Logs are automatically generated:

```bash
/var/log/vps-apt-YYYY-MM-DD-HHMMSS.log
```

Useful for:
- auditing
- troubleshooting
- maintenance records

---

# Script 2 — `apt-safe.sh`

## Description

Lightweight APT utility focused on:
- package visibility
- security inspection
- dry-runs
- safe upgrade operations

This script is simpler and suitable for:
- smaller VPS setups
- quick maintenance tasks
- non-production environments
- testing

---

# Installation

```bash
chmod +x apt-safe.sh
```

---

# Commands

## Help

```bash
./apt-safe.sh help
```

---

## Package Status

```bash
./apt-safe.sh status
```

Shows available upgrades.

---

## Dry Run

```bash
./apt-safe.sh dry-run
```

Simulates upgrade safely.

---

## Security Updates

```bash
./apt-safe.sh security
```

Checks for security-related upgrades.

---

## Full Upgrade

```bash
./apt-safe.sh upgrade
```

Runs:
- `apt update`
- `apt-get upgrade`
- cleanup tasks

---

## Security Upgrade Only

```bash
./apt-safe.sh security-upg
```

Uses:

```bash
unattended-upgrade -d
```

If available.

Fallback:

```bash
apt-get upgrade -y
```

---

## Docker Package Visibility

```bash
./apt-safe.sh list-docker
```

Lists installed Docker-related packages.

---

# Recommended Production Workflow

## 1. Check available updates

```bash
./vps-apt-manager.sh status
```

---

## 2. Simulate upgrade

```bash
./vps-apt-manager.sh dry-run
```

---

## 3. Validate Docker runtime

```bash
./vps-apt-manager.sh docker-check
```

---

## 4. Run maintenance upgrade

```bash
./vps-apt-manager.sh upgrade
```

---

## 5. Reboot only if necessary

```bash
./vps-apt-manager.sh reboot-check
```

---

# Best Practices

## Recommended

- Always run `dry-run` first
- Upgrade during maintenance windows
- Keep VPS snapshots/backups
- Validate Docker containers after upgrades
- Use SSH keys instead of passwords
- Review logs after upgrades

---

## Avoid

- Blind `apt full-upgrade -y`
- Automatic reboots in production
- Unattended upgrades without testing
- Kernel upgrades during peak traffic
- Upgrading all VPS simultaneously

---

# Disclaimer

Always test upgrades in staging or non-production environments before applying to production systems.

These scripts are provided as operational utilities and should be adapted to your infrastructure requirements.
