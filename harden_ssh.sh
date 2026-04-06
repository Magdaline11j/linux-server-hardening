#!/bin/bash
# harden_ssh.sh - Applies security policies to /etc/ssh/sshd_config

set -e

# Source configuration
if [ -f "config.env" ]; then
    source config.env
else
    echo "Warning: config.env not found. Using default settings."
    SSH_PORT=22
fi

SSHD_CONFIG="/etc/ssh/sshd_config"

# Check if SSH daemon is installed
if [ ! -f "$SSHD_CONFIG" ]; then
    echo "[!] SSH server config not found ($SSHD_CONFIG). Installing openssh-server..."
    apt-get update && apt-get install -y openssh-server
fi
BACKUP_DATE=$(date +%Y%m%d%H%M%S)

echo "[*] Creating backup of $SSHD_CONFIG..."
cp "$SSHD_CONFIG" "${SSHD_CONFIG}.bak.${BACKUP_DATE}"
echo "    Backup available at: ${SSHD_CONFIG}.bak.${BACKUP_DATE}"

# Function to safely update sshd_config options
function update_sshd_config() {
    local key="$1"
    local value="$2"
    local file="$3"
    
    # If the key exists (even if commented out), replace it. Otherwise, append it.
    if grep -Eiq "^#?${key}\s+" "$file"; then
        sed -i -E "s/^#?${key}\s+.*/${key} ${value}/I" "$file"
    else
        echo "${key} ${value}" >> "$file"
    fi
}

echo "[*] Configuring SSH Policies..."

# Disable Root Login
update_sshd_config "PermitRootLogin" "no" "$SSHD_CONFIG"

# Change default SSH port if specified
if [ "$SSH_PORT" != "22" ] && [ -n "$SSH_PORT" ]; then
    update_sshd_config "Port" "$SSH_PORT" "$SSHD_CONFIG"
    echo "    SSH Port changed to $SSH_PORT. Ensure your firewall is updated."
fi

# Enforce Key-Based Authentication
update_sshd_config "PasswordAuthentication" "no" "$SSHD_CONFIG"
update_sshd_config "PubkeyAuthentication" "yes" "$SSHD_CONFIG"
update_sshd_config "PermitEmptyPasswords" "no" "$SSHD_CONFIG"

# Disable X11 Forwarding (often not needed on servers)
update_sshd_config "X11Forwarding" "no" "$SSHD_CONFIG"

# Limit Authentication Tries to 3
update_sshd_config "MaxAuthTries" "3" "$SSHD_CONFIG"

# Configure idle timeout intervals to prevent abandoned sessions (300 seconds = 5 minutes)
update_sshd_config "ClientAliveInterval" "300" "$SSHD_CONFIG"
update_sshd_config "ClientAliveCountMax" "2" "$SSHD_CONFIG"

# Apply user/group restrictions if provided in config.env
if [ -n "$ALLOW_USERS" ]; then
    update_sshd_config "AllowUsers" "$ALLOW_USERS" "$SSHD_CONFIG"
fi

if [ -n "$ALLOW_GROUPS" ]; then
    update_sshd_config "AllowGroups" "$ALLOW_GROUPS" "$SSHD_CONFIG"
fi

echo "[*] Restarting SSH Service..."
if command -v systemctl >/dev/null 2>&1; then
    systemctl restart ssh
elif command -v service >/dev/null 2>&1; then
    service ssh restart
else
    /etc/init.d/ssh restart
fi

echo "[*] SSH Hardening complete!"
