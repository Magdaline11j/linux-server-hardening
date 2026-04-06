#!/bin/bash
# main.sh - Orchestrator script for Linux Server Hardening

set -e

# Ensure script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "[-] Please run as root (or use sudo)."
  exit 1
fi

echo "========================================================="
echo "      Linux Server Hardening - Initial Setup Script      "
echo "========================================================="

# Check execution permissions of other scripts
chmod +x harden_ssh.sh
chmod +x setup_firewall.sh

# Run SSH Hardening
echo ""
echo "[>] Starting SSH Hardening..."
./harden_ssh.sh || { echo "[-] SSH Hardening failed. Exiting."; exit 1; }

# Run Firewall Setup
echo ""
echo "[>] Starting Firewall (UFW) and Fail2Ban Setup..."
./setup_firewall.sh || { echo "[-] Firewall setup failed. Exiting."; exit 1; }

echo ""
echo "========================================================="
echo "    [+] Server Hardening Process Completed Successfully  "
echo "========================================================="
echo "Disclaimer: Test your SSH connection via a NEW terminal window BEFORE closing your current session."
