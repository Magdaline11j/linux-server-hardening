# Linux Server Hardening using SSH Configuration and Security Policies

This project provides a set of automated Bash scripts designed to secure a freshly provisioned Linux server (Debian/Ubuntu-based) by hardening SSH access, setting up a firewall, and implementing intrusion prevention measures against brute-force attacks.

## Table of Contents
- [Features](#features)
- [Prerequisites](#prerequisites)
- [How to Run This Project](#how-to-run-this-project)
- [Configuration](#configuration)
- [Important Warnings](#important-warnings)

## Features

1. **SSH Hardening (`harden_ssh.sh`)**:
   - Disables `root` SSH login.
   - Disables password authentication (enforces SSH key usage).
   - Disables empty passwords.
   - Restricts authentication attempts.
   - Sets idle session timeouts.
2. **Firewall & Intrusion Prevention (`setup_firewall.sh`)**:
   - Installs and configures `ufw` (Uncomplicated Firewall) with a secure default-deny profile.
   - Opens necessary SSH ports.
   - Installs and configures `fail2ban` to monitor SSH logs and block malicious IPs automatically.

## Prerequisites

- **A Debian/Ubuntu based Linux server.** Some commands (`apt-get`, `ufw`) assume this environment.
- **Root or SSH sudo access** on that server.
- **SSH Key Authentication MUST BE CONFIGURED BEFORE RUNNING.** Because password authentication will be turned off, you must ensure you have copied your SSH public key to `~/.ssh/authorized_keys` for your user account.

## How to Run This Project

Since you are likely developing these scripts on your local machine, you need to transfer them to your remote Linux server and execute them.

### Step 1: Transfer Files to the Linux Server

Use `scp` (Secure Copy Protocol) to move the files from your machine to the remote server.

```bash
# Example command to run from your local Windows machine
scp -r "c:\Linux Server Hardening using SSH" your_user@your_linux_server_ip:/home/your_user/
```

### Step 2: Connect to the Server

```bash
ssh your_user@your_linux_server_ip
```

### Step 3: Run the Scripts

Navigate into the transferred directory and run the orchestrator script with root privileges:

```bash
cd "/home/your_user/Linux Server Hardening using SSH"

# Edit config.env if needed before running!
# nano config.env

# Make scripts executable
chmod +x *.sh

# Execute the main orchestrator script using sudo
sudo ./main.sh
```

## Configuration

You can customize the deployment by editing the `config.env` file **before** running the scripts:
- `SSH_PORT`: Change the default SSH port (e.g., to 2222) to avoid automated bot scanning.
- `ALLOW_USERS`: Specify only certain usernames that are allowed to log in via SSH (e.g., `ALLOW_USERS="admin john"`).
- `ADDITIONAL_PORTS`: Add other ports you want to keep open (e.g., `80 443` for web servers).

## Important Warnings

> [!WARNING]
> Testing Access After Hardening
> Open a **new terminal window** and attempt to log in to the server using your SSH key. If you are successful, it is safe to close your original session. If you get locked out, you can use your original retained session to roll back changes (e.g., restoring `/etc/ssh/sshd_config.bak` or disabling UFW).

## Starting the Web UI Dashboard

A stunning hacker-themed web dashboard is included to allow you to trigger the server hardening graphically!

### Prerequisites:
You must have Node.js and npm installed. Check by running:
```bash
node -v
npm -v
```
*(If you do not have them on Ubuntu, run `sudo apt update && sudo apt install nodejs npm`)*

### How to access the Dashboard:
```bash
# 1. Install dependencies
npm install

# 2. Start the server
node server.js
```
The console will print out instructions. Open your web browser and navigate to `http://localhost:3000` to interact with the Server Hardening Web Interface.
