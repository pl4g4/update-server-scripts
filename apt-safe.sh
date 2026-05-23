#!/usr/bin/env bash

set -euo pipefail

LOG="/var/log/apt-safe-$(date +%F-%H%M%S).log"

show_help() {
cat <<EOF
APT SAFE MANAGER

Usage:
  ./apt-safe.sh [command]

Commands:
  help            Show this help menu
  status          Show upgradable packages
  security        Show security updates only
  dry-run         Simulate full upgrade
  upgrade         Full upgrade (interactive safe mode)
  security-upg    Apply security updates only
  list-docker     Show docker-related packages
  reboot-check    Show if reboot is required

Examples:
  ./apt-safe.sh status
  ./apt-safe.sh dry-run
EOF
}

status() {
  echo "Updating package list..."
  sudo apt update | tee -a "$LOG"

  echo "Upgradable packages:"
  apt list --upgradable | tee -a "$LOG"
}

security() {
  echo "Checking security updates..."
  apt-get -s upgrade | grep -i security || echo "No explicit security updates detected"
}

dry_run() {
  sudo apt-get -s upgrade | tee -a "$LOG"
}

security_upgrade() {
  echo "Applying security updates..."
  sudo unattended-upgrade -d || sudo apt-get upgrade -y
}

full_upgrade() {
  echo "Running FULL upgrade (safe mode)..."

  echo "Step 1: Update"
  sudo apt update

  echo "Step 2: Upgrade"
  sudo apt-get upgrade -y

  echo "Step 3: Cleanup"
  sudo apt autoremove -y
  sudo apt autoclean
}

docker_packages() {
  echo "Docker-related installed packages:"
  dpkg -l | grep -i docker || echo "No docker packages found"
}

reboot_check() {
  if [ -f /var/run/reboot-required ]; then
    echo "⚠ Reboot required"
    cat /var/run/reboot-required.pkgs || true
  else
    echo "No reboot required"
  fi
}

case "${1:-help}" in
  help) show_help ;;
  status) status ;;
  security) security ;;
  dry-run) dry_run ;;
  upgrade) full_upgrade ;;
  security-upg) security_upgrade ;;
  list-docker) docker_packages ;;
  reboot-check) reboot_check ;;
  *) show_help ;;
esac