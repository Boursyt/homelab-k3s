# Hardware

Metrics, alerts and dashboards of the physical side: disks, UPS, NAS containers, internet speed.

| File | Content |
|---|---|
| `daemonset-smartctl-exporter.yaml`, `vmpodscrape-smartctl-exporter.yaml` | SMART health of the OptiPlex disks (privileged, amd64 nodes only: SD cards have no SMART) |
| `vmstaticscrape-smartctl-nas.yaml` | SMART exporter of the NAS (`:9633`) |
| `vmstaticscrape-nut-nas.yaml` | UPS exporter of the NAS (`:9199`) |
| `vmstaticscrape-cadvisor-nas.yaml`, `vmstaticscrape-doco-cd-nas.yaml` | NAS Docker containers and doco-cd (`:9120`) |
| `cronjob-speedtest.yaml` | internet speed from a node every 6 h |
| `vmrule-hardware.yaml` | alerts: UPS, disks (SMART, wear, temperature), NAS link, CPU and memory pressure |
| `ups.json`, `nas-docker.json`, `plugs.json` | Grafana dashboards: UPS, NAS containers, Zigbee plugs power and cost |

The objects live in the `monitoring` namespace (created by `k3s/metrics`).
