#!/bin/bash
# setup_firewall.sh - Configures UFW and Fail2Ban

set -e

# Source configuration
if [ -f "config.env" ]; then
    source config.env
else
    SSH_PORT=22
    ADDITIONAL_PORTS=""
fi

echo "[*] Setting up UFW (Uncomplicated Firewall)..."

# Check if UFW is installed, install if not (assuming Debian/Ubuntu)
if ! command -v ufw >/dev/null 2>&1; then
    echo "    UFW not found. Attempting to install (requires apt)..."
    apt-get update && apt-get install -y ufw
fi

# Set default policies
ufw default deny incoming
ufw default allow outgoing

# Always allow SSH
echo "    Allowing SSH Port ($SSH_PORT)..."
ufw allow "$SSH_PORT"/tcp

# Allow additional ports from config
if [ -n "$ADDITIONAL_PORTS" ]; then
    for port in $ADDITIONAL_PORTS; do
        echo "    Allowing Port $port..."
        ufw allow "$port"
    done
fi

# Enable UFW (forced to prevent interactive prompt)
echo "y" | ufw enable

echo "[*] UFW configuration complete."
ufw status verbose

echo "[*] Setting up Fail2Ban..."

# Check if Fail2Ban is installed
if ! command -v fail2ban-client >/dev/null 2>&1; then
    echo "    Fail2Ban not found. Attempting to install (requires apt)..."
    apt-get update && apt-get install -y fail2ban
fi

# Create local config file for SSH jail
FAIL2BAN_LOCAL="/etc/fail2ban/jail.local"

cat > "$FAIL2BAN_LOCAL" <<EOF
[DEFAULT]
bantime = 1h
findtime = 10m
maxretry = 5

[sshd]
enabled = true
port = $SSH_PORT
logpath = %(sshd_log)s
backend = %(sshd_backend)s
EOF

echo "    Fail2Ban configured with custom jail.local rules."

echo "[*] Restarting Fail2Ban..."
if command -v systemctl >/dev/null 2>&1; then
    systemctl restart fail2ban
    systemctl enable fail2ban
elif command -v service >/dev/null 2>&1; then
    service fail2ban restart
else
    /etc/init.d/fail2ban restart
fi

echo "[*] Firewall and Fail2Ban setup complete!"
