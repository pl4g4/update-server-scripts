#!/usr/bin/env bash

set -euo pipefail

LOG="/var/log/vps-apt-$(date +%F-%H%M%S).log"

print_header() {
  echo "===================================="
  echo " VPS SAFE APT MANAGER"
  echo "===================================="
  echo ""
}

help() {
cat <<EOF
VPS SAFE APT MANAGER

Usage:
  ./vps-apt-manager.sh <command>

Commands:
  status          Show upgradable packages
  dry-run         Simulate upgrade (safe)
  security        Show security-related updates
  upgrade         Full upgrade (interactive safe mode)
  reboot-check    Check if reboot required
  docker-check    Verify Docker + container health
  help            Show this menu

Examples:
  ./vps-apt-manager.sh status
  ./vps-apt-manager.sh dry-run
EOF
}

status() {
  print_header
  echo "[1] Updating package lists..."
  sudo apt update | tee -a "$LOG"

  echo ""
  echo "[2] Upgradable packages:"
  apt list --upgradable | tee -a "$LOG"
}

dry_run() {
  print_header
  echo "[DRY RUN] Simulating upgrade..."
  sudo apt-get -s upgrade | tee -a "$LOG"
}

security() {
  print_header
  echo "[SECURITY CHECK] scanning for security updates..."

  sudo apt update > /dev/null

  apt-get -s upgrade | grep -i security || {
    echo "No explicit security-only updates detected"
  }
}

upgrade() {
  print_header

  echo "[STEP 1] Updating package list..."
  sudo apt update | tee -a "$LOG"

  echo ""
  echo "[STEP 2] Upgradable packages:"
  apt list --upgradable | tee -a "$LOG"

  echo ""
  echo "Do you want to proceed with FULL upgrade? (yes/no)"
  read -r confirm

  if [[ "$confirm" != "yes" ]]; then
    echo "Upgrade cancelled."
    exit 0
  fi

  echo ""
  echo "[STEP 3] Running upgrade..."
  sudo DEBIAN_FRONTEND=noninteractive apt-get upgrade -y | tee -a "$LOG"

  echo ""
  echo "[STEP 4] Cleanup..."
  sudo apt autoremove -y
  sudo apt autoclean

  echo ""
  echo "[STEP 5] Checking reboot requirement..."
  reboot_check silent

  echo ""
  echo "[STEP 6] Docker health check..."
  docker_check silent
}

reboot_check() {
  if [ -f /var/run/reboot-required ]; then
    echo "⚠ REBOOT REQUIRED"
    cat /var/run/reboot-required.pkgs || true

    if [[ "${1:-}" != "silent" ]]; then
      echo ""
      echo "Do you want to reboot now? (yes/no)"
      read -r answer

      if [[ "$answer" == "yes" ]]; then
        sudo reboot
      else
        echo "Reboot skipped."
      fi
    fi
  else
    echo "No reboot required."
  fi
}

docker_check() {
  print_header
  echo "[DOCKER CHECK] verifying Docker status..."

  if ! command -v docker >/dev/null 2>&1; then
    echo "Docker not installed."
    return 0
  fi

  echo "Docker version:"
  docker --version

  echo ""
  echo "Running containers:"
  docker ps || true

  echo ""
  echo "Container health summary:"
  docker ps --format "table {{.Names}}\t{{.Status}}"
}

case "${1:-help}" in
  help) help ;;
  status) status ;;
  dry-run) dry_run ;;
  security) security ;;
  upgrade) upgrade ;;
  reboot-check) reboot_check ;;
  docker-check) docker_check ;;
  *) help ;;
esac