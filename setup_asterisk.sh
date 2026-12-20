#!/usr/bin/env bash
# Run this INSIDE your Ubuntu VM (VirtualBox), not on Windows.
# It installs Asterisk and drops in the two config files.
set -e

echo ">>> Installing Asterisk..."
sudo apt update
sudo apt install -y asterisk

echo ">>> Backing up the stock configs..."
sudo cp /etc/asterisk/pjsip.conf      /etc/asterisk/pjsip.conf.orig      2>/dev/null || true
sudo cp /etc/asterisk/extensions.conf /etc/asterisk/extensions.conf.orig 2>/dev/null || true

echo ">>> Installing the lab configs..."
# Assumes you copied pjsip.conf and extensions.conf next to this script.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
sudo cp "$SCRIPT_DIR/pjsip.conf"      /etc/asterisk/pjsip.conf
sudo cp "$SCRIPT_DIR/extensions.conf" /etc/asterisk/extensions.conf

echo ">>> Restarting Asterisk..."
sudo systemctl enable asterisk
sudo systemctl restart asterisk
sleep 2

echo ">>> Done. Your PBX IP address is:"
hostname -I | awk '{print $1}'
echo ">>> Point both softphones at that IP, port 5060."
echo ">>> Check registrations with:  sudo asterisk -rx 'pjsip show endpoints'"
