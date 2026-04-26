# Root SSH Key Setup

Fast helper script for adding a public SSH key to `/root/.ssh/authorized_keys`.

It also configures SSH so root can log in with SSH keys, while password login stays disabled.

## Usage

Run this on the VPS as root:

```bash
curl -fsSL https://raw.githubusercontent.com/Arianrv/Easy-root-sshkey-setup/main/add_root_ssh_key.sh -o /tmp/add_root_ssh_key.sh
chmod +x /tmp/add_root_ssh_key.sh
bash /tmp/add_root_ssh_key.sh
```

Then paste your **public** SSH key.

## Warning

Never paste a private key.

Public keys usually start with:

```text
ssh-ed25519
ssh-rsa
ecdsa-sha2-nistp256
```
Done
