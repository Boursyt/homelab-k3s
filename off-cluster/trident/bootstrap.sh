#!/bin/bash
# Rebuild trident on a fresh Debian VPS, from the Mac: ./bootstrap.sh <ssh host>
# Needs passwordless sudo on the VPS, and sops with the age key on the Mac.
set -euo pipefail
cd "$(dirname "$0")"
H=${1:?usage: $0 <ssh host>}

ssh "$H" 'command -v docker >/dev/null || curl -fsSL https://get.docker.com | sudo sh; sudo usermod -aG docker "$USER"'
d=$(ssh "$H" mktemp -d)
tar -C host/files -cf - . | ssh "$H" "tar -xf - -C $d"
sops -d --extract '["stringData"]["private-key"]' secret-wireguard.sops.yaml \
  | ssh "$H" "sudo sh -c 'read -r k; WG_PRIVATE_KEY=\$k DRY_RUN=0 bash $d/apply.sh'; rm -rf $d"
ssh "$H" 'mkdir -p ~/doco-cd/data'
sed "s#/home/hypto#$(ssh "$H" 'echo $HOME')#" doco-cd/compose.yaml | ssh "$H" 'cat > ~/doco-cd/compose.yaml'
ssh "$H" 'sudo docker compose -f ~/doco-cd/compose.yaml up -d'
