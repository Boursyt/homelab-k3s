#!/bin/bash
# Host configuration of a k3s node, run as root on the host. DRY_RUN=1 (default) only reports.
# Never touches the network setup, never restarts k3s, never upgrades a package.
set -euo pipefail
cd "$(dirname "$0")"
DRY_RUN=${DRY_RUN:-1}
umask 077
node=$(hostname)
optiplex=0; pi=0; server=0
[ -d /boot/firmware ] && pi=1 || optiplex=1
[ -e /etc/systemd/system/k3s.service ] && server=1

run() { if [ "$DRY_RUN" = 0 ]; then "$@"; else echo "  would run: $*"; fi; }
# put <source> <destination> <mode>: true when the destination differs
put() {
  cmp -s "$1" "$2" && return 1
  echo "differs: $2"
  run install -D -m "$3" "$1" "$2"
}
enable() { systemctl is-enabled -q "$1" 2>/dev/null || run systemctl enable --now "$1"; }

packages=(curl sudo nfs-common wireguard nftables prometheus-node-exporter sysstat btop tcpdump vim smartmontools)
[ $optiplex = 1 ] && packages+=(open-iscsi)
missing=()
for p in "${packages[@]}"; do
  dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q 'ok installed' || missing+=("$p")
done
if [ ${#missing[@]} -gt 0 ]; then
  echo "missing packages: ${missing[*]}"
  run apt-get update -q
  run env DEBIAN_FRONTEND=noninteractive apt-get install -y -q --no-upgrade "${missing[@]}"
fi

put bbr.conf /etc/modules-load.d/bbr.conf 644 && run modprobe tcp_bbr
put 90-bbr.conf /etc/sysctl.d/90-bbr.conf 644 && run sysctl -q --system

journal=0
put 50-persistent.conf /etc/systemd/journald.conf.d/50-persistent.conf 644 && journal=1
put size.conf /etc/systemd/journald.conf.d/size.conf 644 && journal=1
[ $journal = 1 ] && run systemctl restart systemd-journald

masked=(openipmi.service)
[ $pi = 1 ] && masked+=(smartmontools.service)
[ $optiplex = 1 ] && masked+=(swap.target)
for u in "${masked[@]}"; do
  [ "$(systemctl is-enabled "$u" 2>/dev/null || true)" = masked ] || { echo "not masked: $u"; run systemctl mask "$u"; }
done

if [ $pi = 1 ] && [ -e /etc/log2ram.conf ]; then
  put log2ram.conf /etc/log2ram.conf 644 && echo "  log2ram reads it at next boot"
fi

units=0
if [ $optiplex = 1 ]; then
  put data-mounts.conf /etc/systemd/system/k3s.service.d/data-mounts.conf 644 && units=1
fi
if [ $server = 1 ]; then
  put reap-unknown-pods.sh /usr/local/bin/reap-unknown-pods.sh 755 && units=1
  put reap-unknown-pods.service /etc/systemd/system/reap-unknown-pods.service 644 && units=1
  put reap-unknown-pods.timer /etc/systemd/system/reap-unknown-pods.timer 644 && units=1
fi
[ $units = 1 ] && run systemctl daemon-reload
[ $server = 1 ] && enable reap-unknown-pods.timer
[ $optiplex = 1 ] && enable iscsid.socket

if [ -e "config-$node.yaml" ]; then
  put "config-$node.yaml" /etc/rancher/k3s/config.yaml 644 && echo "  k3s restart needed (by hand, one node at a time)"
fi

# WireGuard: the file is written, the running interface is left alone (applied at the next restart)
if [ -e "wg0-$node.conf" ]; then
  tpl=$(<"wg0-$node.conf")
  if [[ $tpl == *@PRIVATE_KEY@* ]]; then
    key=$(sed -n 's/^[[:space:]]*PrivateKey *= *//p' /etc/wireguard/wg0.conf 2>/dev/null || true)
    [ -n "$key" ] || { echo "no WireGuard private key" >&2; exit 1; }
    tpl=${tpl//@PRIVATE_KEY@/$key}
  fi
  rendered=$(mktemp)
  printf '%s\n' "$tpl" > "$rendered"
  put "$rendered" /etc/wireguard/wg0.conf 600 || true
  rm -f "$rendered"
  if [ -e /etc/wireguard/wg0.conf ]; then enable wg-quick@wg0; fi
fi

echo "node $node checked (DRY_RUN=$DRY_RUN)"
