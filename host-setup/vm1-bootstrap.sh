#!/usr/bin/env bash
# vm1-bootstrap.sh — run INSIDE VM1 after Ubuntu Server is installed and
# the host-only network (netplan) is up. Installs the Lab 0 base tools,
# Docker Engine + Compose, and the firewall. Steps 3–5 of Lab 0.0.1.
#
# Copy this file into VM1 (e.g. via scp or shared folder) and run:
#   chmod +x vm1-bootstrap.sh && ./vm1-bootstrap.sh
set -euo pipefail

echo "==> 1/4  System update + base tools"
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y git curl bind9-dnsutils net-tools ufw tree ca-certificates gnupg

echo "==> 2/4  Docker Engine + Compose plugin (official Docker repo)"
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker "$USER"

echo "==> 3/4  Firewall (allow SSH first, then enable)"
sudo ufw allow OpenSSH
sudo ufw --force enable
sudo ufw status verbose

echo "==> 4/4  Done."
echo "Log out and back in (or run: newgrp docker), then verify:"
echo "    docker run --rm hello-world"
echo "    docker compose version"
echo "    dig -v"
