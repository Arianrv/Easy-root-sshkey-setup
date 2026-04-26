#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "ERROR: Run this script as root."
  echo "Example: sudo bash add_root_ssh_key.sh"
  exit 1
fi

echo "Paste the PUBLIC ssh key for root, then press Enter:"
read -r SSH_PUBLIC_KEY

if ! echo "$SSH_PUBLIC_KEY" | grep -Eq '^(ssh-ed25519|ssh-rsa|ecdsa-sha2-nistp256|ecdsa-sha2-nistp384|ecdsa-sha2-nistp521|sk-ssh-ed25519) '; then
  echo "ERROR: This does not look like a valid PUBLIC SSH key."
  echo "Do NOT paste a private key."
  echo "Public keys usually start with ssh-ed25519 or ssh-rsa."
  exit 1
fi

mkdir -p /root/.ssh
chmod 700 /root/.ssh
touch /root/.ssh/authorized_keys
chmod 600 /root/.ssh/authorized_keys

if grep -qxF "$SSH_PUBLIC_KEY" /root/.ssh/authorized_keys; then
  echo "Key already exists in /root/.ssh/authorized_keys"
else
  echo "$SSH_PUBLIC_KEY" >> /root/.ssh/authorized_keys
  echo "Added key to /root/.ssh/authorized_keys"
fi

chown -R root:root /root/.ssh

SSHD_CONFIG="/etc/ssh/sshd_config"
cp "$SSHD_CONFIG" "$SSHD_CONFIG.bak.$(date +%Y%m%d%H%M%S)"

if grep -qE '^[#[:space:]]*PermitRootLogin' "$SSHD_CONFIG"; then
  sed -i 's/^[#[:space:]]*PermitRootLogin.*/PermitRootLogin prohibit-password/' "$SSHD_CONFIG"
else
  echo 'PermitRootLogin prohibit-password' >> "$SSHD_CONFIG"
fi

if grep -qE '^[#[:space:]]*PubkeyAuthentication' "$SSHD_CONFIG"; then
  sed -i 's/^[#[:space:]]*PubkeyAuthentication.*/PubkeyAuthentication yes/' "$SSHD_CONFIG"
else
  echo 'PubkeyAuthentication yes' >> "$SSHD_CONFIG"
fi

if grep -qE '^[#[:space:]]*PasswordAuthentication' "$SSHD_CONFIG"; then
  sed -i 's/^[#[:space:]]*PasswordAuthentication.*/PasswordAuthentication no/' "$SSHD_CONFIG"
else
  echo 'PasswordAuthentication no' >> "$SSHD_CONFIG"
fi

if grep -qE '^AllowUsers[[:space:]]+' "$SSHD_CONFIG"; then
  if ! grep -E '^AllowUsers[[:space:]]+' "$SSHD_CONFIG" | grep -qw root; then
    sed -i '/^AllowUsers[[:space:]]\+/ s/$/ root/' "$SSHD_CONFIG"
    echo "Added root to AllowUsers"
  fi
fi

sshd -t

systemctl reload ssh 2>/dev/null || \
systemctl reload sshd 2>/dev/null || \
service ssh reload 2>/dev/null || \
service sshd reload 2>/dev/null

echo
echo "DONE."
echo "Open a NEW terminal and test:"
echo "ssh root@YOUR_SERVER_IP"
echo
echo "Do NOT close this current root session until the new SSH login works."if grep -qE '^[#[:space:]]*PermitRootLogin' "$SSHD_CONFIG"; then
  sed -i 's/^[#[:space:]]*PermitRootLogin.*/PermitRootLogin prohibit-password/' "$SSHD_CONFIG"
else
  echo 'PermitRootLogin prohibit-password' >> "$SSHD_CONFIG"
fi

if grep -qE '^[#[:space:]]*PubkeyAuthentication' "$SSHD_CONFIG"; then
  sed -i 's/^[#[:space:]]*PubkeyAuthentication.*/PubkeyAuthentication yes/' "$SSHD_CONFIG"
else
  echo 'PubkeyAuthentication yes' >> "$SSHD_CONFIG"
fi

if grep -qE '^[#[:space:]]*PasswordAuthentication' "$SSHD_CONFIG"; then
  sed -i 's/^[#[:space:]]*PasswordAuthentication.*/PasswordAuthentication no/' "$SSHD_CONFIG"
else
  echo 'PasswordAuthentication no' >> "$SSHD_CONFIG"
fi

if grep -qE '^AllowUsers[[:space:]]+' "$SSHD_CONFIG"; then
  if ! grep -E '^AllowUsers[[:space:]]+' "$SSHD_CONFIG" | grep -qw root; then
    sed -i '/^AllowUsers[[:space:]]\+/ s/$/ root/' "$SSHD_CONFIG"
    echo "Added root to AllowUsers"
  fi
fi

sshd -t

systemctl reload ssh 2>/dev/null || \
systemctl reload sshd 2>/dev/null || \
service ssh reload 2>/dev/null || \
service sshd reload 2>/dev/null

echo
echo "DONE."
echo "Open a NEW terminal and test:"
echo "ssh root@YOUR_SERVER_IP"
echo
echo "Do NOT close this current root session until the new SSH login works."
