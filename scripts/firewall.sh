#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y ufw

sudo ufw default deny incoming
sudo ufw default allow outgoing

sudo ufw allow "${SSH_PORT:-22}/tcp"
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 443/udp

sudo ufw enable
sudo ufw status verbose