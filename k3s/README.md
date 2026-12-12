# k3s

The cluster platform: what every hosted service relies on.

| Path | Content |
|---|---|
| `flux/` | GitOps: Flux applies the repository from GitHub |
| `nodes/` | k3s config of each Pi, systemd timer (copied to the nodes, not applied) |
| `kube-vip/` | API virtual IP |
| `traefik/` | ingress controller config |
| `crowdsec/` | CrowdSec LAPI, log agent and AppSec WAF |
| `cert-manager/` | TLS certificates |
| `nfs/` | NFS volumes on the NAS |
| `devices/` | host devices (Zigbee dongle) as Kubernetes resources |
| `system-upgrade/` | automatic k3s upgrades |
| `databases/` | Service to the NAS PostgreSQL |
| `backup/` | Postgres dumps and restic backups |
| `metrics/` | metrics collection into VictoriaMetrics |
| `grafana/` | dashboards |
| `hardware/` | SMART, UPS and NAS Docker metrics, speedtest, their alerts and dashboards, Zigbee plugs power dashboard |
