#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "=============================================="
echo "    Sunshine Installer for Fedora Desktop     "
echo "=============================================="

# Prevent running the entire script as root (breaks systemctl --user)
if [ "$EUID" -eq 0 ]; then
  echo "Error: Please run this script as your normal user, NOT as root."
  echo "The script will automatically prompt for your sudo password when needed."
  exit 1
fi

echo -e "\n[1/4] Enabling the official stable repository..."
sudo dnf copr enable lizardbyte/stable -y

echo -e "\n[2/4] Installing Sunshine..."
sudo dnf install -y Sunshine

echo -e "\n[3/4] Configuring the firewall for Moonlight..."
# TCP Ports
sudo firewall-cmd --permanent --add-port=47984-47990/tcp
sudo firewall-cmd --permanent --add-port=48010/tcp
# UDP Ports
sudo firewall-cmd --permanent --add-port=47998-48000/udp
sudo firewall-cmd --permanent --add-port=48002/udp
sudo firewall-cmd --permanent --add-port=48010/udp
# Reload firewall rules
sudo firewall-cmd --reload

# setup sunshine to use the wayland permission
mkdir -p ~/.config/sunshine
echo "capture = portal" >> ~/.config/sunshine/sunshine.conf

echo -e "\n[4/4] Starting and enabling the Sunshine background service..."
# This must be run as the standard user, which is why we didn't run the script as root
systemctl --user --now enable app-dev.lizardbyte.app.Sunshine

echo -e "\n=============================================="
echo "            Installation Complete!            "
echo "=============================================="
echo "Next Steps:"
echo "1. Open your web browser and go to: https://localhost:47990"
echo "2. Ignore the security warning and proceed (it's a local connection)."
echo "3. Set up your admin username and password."
echo "4. Open Moonlight on your phone, click your PC, and type the PIN into the web UI."
echo "=============================================="
