#!/bin/bash
# Host configuration of trident, run as root on the host. DRY_RUN=1 (default) only reports.
set -euo pipefail
cd "$(dirname "$0")"
DRY_RUN=${DRY_RUN:-1}
umask 077

run() { if [ "$DRY_RUN" = 0 ]; then "$@"; else echo "  would run: $*"; fi; }

# put <source> <destination> <mode>: true when the destination differs
put() {
  cmp -s "$1" "$2" && return 1
  echo "differs: $2"
  run install -D -m "$3" "$1" "$2"
}

missing=()
for p in nftables wireguard-tools iptables prometheus-node-exporter unattended-upgrades; do
  dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q 'ok installed' || missing+=("$p")
done
if [ ${#missing[@]} -gt 0 ]; then
  run apt-get update -q
  run env DEBIAN_FRONTEND=noninteractive apt-get install -y -q "${missing[@]}"
fi

sysctl_changed=0
put bbr.conf /etc/modules-load.d/bbr.conf 644 && run modprobe tcp_bbr
put 90-bbr.conf /etc/sysctl.d/90-bbr.conf 644 && sysctl_changed=1
put 60-unprivileged-ports.conf /etc/sysctl.d/60-unprivileged-ports.conf 644 && sysctl_changed=1
[ $sysctl_changed = 1 ] && run sysctl -q --system

# never load a rule set that would lock SSH or WireGuard out
grep -q 'tcp dport 22 accept' hostfw.nft && grep -q 'udp dport 51820 accept' hostfw.nft
command -v nft >/dev/null && nft -c -f hostfw.nft
fw_changed=0
put hostfw.nft /etc/nftables.d/hostfw.nft 644 && fw_changed=1
put hostfw.service /etc/systemd/system/hostfw.service 644 && fw_changed=1
if [ $fw_changed = 1 ]; then
  run systemctl daemon-reload
  run systemctl enable hostfw
  run nft -f /etc/nftables.d/hostfw.nft
  run systemctl start hostfw
fi

key=${WG_PRIVATE_KEY:-$(sed -n 's/^PrivateKey *= *//p' /etc/wireguard/wg0.conf 2>/dev/null || true)}
[ -n "$key" ] || { echo "no WireGuard private key" >&2; exit 1; }
wan=$(ip -4 route show default | awk '{print $5; exit}')
rendered=$(mktemp)
trap 'rm -f "$rendered"' EXIT
tpl=$(<wg0.conf.tpl)
tpl=${tpl//@WAN@/$wan}
printf '%s\n' "${tpl//@PRIVATE_KEY@/$key}" > "$rendered"
if put "$rendered" /etc/wireguard/wg0.conf 600; then
  if wg show wg0 >/dev/null 2>&1; then
    # keeps the tunnel up; PostUp changes only apply at the next restart of wg-quick@wg0
    run bash -c 'wg syncconf wg0 <(wg-quick strip wg0)'
  else
    run systemctl enable --now wg-quick@wg0
  fi
fi

units_changed=0
put wg-lan-failover.sh /usr/local/bin/wg-lan-failover 755 && units_changed=1
put wg-lan-failover.service /etc/systemd/system/wg-lan-failover.service 644 && units_changed=1
put wg-lan-failover.timer /etc/systemd/system/wg-lan-failover.timer 644 && units_changed=1
[ $units_changed = 1 ] && run systemctl daemon-reload
systemctl is-enabled -q wg-lan-failover.timer 2>/dev/null || run systemctl enable --now wg-lan-failover.timer
systemctl is-enabled -q wg-quick@wg0 2>/dev/null || run systemctl enable wg-quick@wg0

echo "host config checked (DRY_RUN=$DRY_RUN)"
