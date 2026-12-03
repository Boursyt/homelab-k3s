# host

Host configuration of trident, applied every 5 minutes by a privileged container.
There is no automatic rollback of the firewall: the script only checks the syntax and that SSH and WireGuard stay open.

| File | Content |
|---|---|
| `compose.yaml` | the container; `DRY_RUN` `"0"` applies, `"1"` only reports (`docker logs host-config`) |
| `files/run.sh` | loop: copies `files/` to the host and runs `apply.sh` there |
| `files/apply.sh` | idempotent apply (also used by `../bootstrap.sh`) |
| `files/hostfw.*` | inbound filter: 22, 80, 443, WireGuard; everything from the VPN |
| `files/wg0.conf.tpl` | WireGuard hub and peers (private key kept on the host, or from SOPS) |
| `files/wg-lan-failover.*` | gives the home VIP to the LAN gateway that answers |
| `files/bbr.conf`, `files/90-bbr.conf` | BBR congestion control |
| `files/60-unprivileged-ports.conf` | lets nginx bind 80 and 443 without root |
