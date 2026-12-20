#!/usr/bin/env bash
# Run INSIDE the Ubuntu VM, after copying pjsip.conf / extensions.conf /
# voicemail.conf into the same folder as this script (or into /tmp).
# Usage:  chmod +x vm_setup.sh && ./vm_setup.sh
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo ">>> [1/5] Installing Asterisk..."
sudo apt update
sudo apt install -y asterisk

echo ">>> [2/5] Backing up stock configs..."
for f in pjsip.conf extensions.conf voicemail.conf; do
  sudo cp "/etc/asterisk/$f" "/etc/asterisk/$f.orig" 2>/dev/null || true
done

echo ">>> [3/5] Installing lab configs..."
for f in pjsip.conf extensions.conf voicemail.conf; do
  if [ -f "$SCRIPT_DIR/$f" ]; then
    sudo cp "$SCRIPT_DIR/$f" "/etc/asterisk/$f"
  elif [ -f "/tmp/$f" ]; then
    sudo cp "/tmp/$f" "/etc/asterisk/$f"
  else
    echo "!!! Could not find $f (looked in $SCRIPT_DIR and /tmp)"; exit 1
  fi
done

echo ">>> [4/5] Opening firewall for SIP + RTP audio..."
sudo ufw allow 5060/udp   || true
sudo ufw allow 10000:20000/udp || true

echo ">>> [5/5] Restarting Asterisk + validating..."
sudo systemctl enable asterisk
sudo systemctl restart asterisk
sleep 3

echo
echo "=================  PBX IP ADDRESS  ================="
ip -4 addr show | grep -oP '(?<=inet\s)192\.168\.[0-9.]+' | head -1
echo "   ^ point both softphones at this IP, port 5060"
echo "===================================================="
echo
echo "--- Endpoints (expect 1001 and 1002) ---"
sudo asterisk -rx "pjsip show endpoints"
echo
echo "--- Dialplan (expect 600 / 700 / 900 mapped) ---"
sudo asterisk -rx "dialplan show internal"
