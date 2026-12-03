# trident

VPS outside the home network: WireGuard hub and public entry point (`nginx/`, forwards `*.lab.pub` to Traefik through the tunnel). Docker installed from Docker's apt repository.

WireGuard hub (10.8.0.1). Only the Traefik VIP (192.168.1.200/32) is reachable through aegis (primary) or keraunos (backup), not the whole LAN (a compromised hub cannot reach the NAS or the nodes);
WireGuard routes a prefix to one peer only, so `wg-lan-failover` moves it to the gateway that answers.

Host files are applied by the `host` stack (doco-cd). It only reports differences (`docker logs host-config`) until `DRY_RUN` is `"0"` in `host/compose.yaml`.

Rebuild on a fresh Debian VPS, from the Mac: `./bootstrap.sh <ssh host>`, then update the IP in DNS and in the WireGuard peers.

| Path | Content |
|---|---|
| `host/` | firewall, WireGuard hub, VIP failover, sysctl (BBR), packages |
| `bootstrap.sh` | rebuilds the VPS: Docker, host files, doco-cd |
| `secret-wireguard.sops.yaml` | private key of the WireGuard hub |
| `nginx/` | public reverse proxy (TLS passthrough), deployed by doco-cd |
| `doco-cd/` | doco-cd: applies `.doco-cd.trident.yml` from git |
