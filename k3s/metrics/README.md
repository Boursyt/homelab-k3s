# Metrics and logs

Collection of every metric into VictoriaMetrics and every pod log into VictoriaLogs, both on the NAS (no Prometheus, no Loki).

| File | Content |
|---|---|
| `namespace.yaml` | `monitoring` namespace |
| `helmrelease-vm-operator.yaml` | VictoriaMetrics operator: runs vmagent / vmalert, reads ServiceMonitors |
| `helmrelease-kps.yaml` | kube-prometheus-stack without Prometheus: CRDs, kube-state-metrics (+ Flux objects as `gotk_resource_info`), rules |
| `vmpodscrape-flux.yaml` | Flux controllers metrics |
| `vmnodescrape-kubelet*.yaml` | kubelet, cAdvisor and probes metrics of every node (node discovery, `job=kubelet`) |
| `service-victoriametrics.yaml` | in-cluster name of VictoriaMetrics |
| `endpointslice-victoriametrics-nas.yaml` | points that Service to the NAS |
| `helmrelease-victoria-logs-collector.yaml` | vlagent DaemonSet: reads `/var/log/pods` on every node, sends to VictoriaLogs |
| `service-victorialogs.yaml`, `endpointslice-victorialogs-nas.yaml` | in-cluster name of VictoriaLogs, pointing to the NAS |
| `vmagent-vmagent.yaml` | scraper, writes to VictoriaMetrics |
| `secret-vmagent-scrape-token.yaml` | token used to scrape the Kubernetes components |
| `daemonset-smartctl-exporter.yaml`, `vmpodscrape-smartctl-exporter.yaml` | SMART health of the OptiPlex disks (privileged, amd64 nodes only: SD cards have no SMART) |
| `vmstaticscrape-smartctl-nas.yaml` | SMART exporter of the NAS (`:9633`) |
| `vmrule-homelab.yaml` | alert rules (backups, nodes, Flux, crash loops, OOM, disks, hardware/SMART) with a `topic` label used by the Discord bot to pick the channel |
| `vmalert-vmalert.yaml` | evaluates the recording rules the Kubernetes dashboards need; its alerts go to the Discord bot (`alerting-bots`, bearer token Secret `alerting-bots-webhook`) |
| `vmrule-apps.yaml` | alert rules for apps (Gatus, Traefik errors and latency), resources and databases, each with a Grafana `dashboard` link carrying the selector |
| `vmrule-crowdsec.yaml`, `vmpodscrape-crowdsec.yaml` | CrowdSec LAPI, agent and AppSec scrape (`:6060`) and alert rules (LAPI/AppSec down, bouncer errors, ban decisions) |
| `vmrule-platform.yaml` | alert rules for etcd, certificates (cert-manager) and the NAS UPS |
| `vmservicescrape-cert-manager.yaml`, `vmstaticscrape-etcd.yaml`, `vmstaticscrape-nut-nas.yaml` | cert-manager metrics, etcd metrics (`:2381`, `etcd-expose-metrics` in the server configs), UPS exporter of the NAS (`:9199`) |
| `vmstaticscrape-*.yaml` | targets outside Kubernetes: node-exporters, NAS Postgres, PgBouncer, cAdvisor, doco-cd (NAS, `:9120`), Home Assistant |
| `cronjob-speedtest.yaml` | internet speed from a node every 6 h |
| `*-vmauth-public.yaml` | read-only VictoriaMetrics proxy for the public Glance: query endpoints only, reachable only from `glance-public` |
| `vmstaticscrape-gatus.yaml`, `vmstaticscrape-gatus-public.yaml` | check results of the private and public Gatus (jobs `gatus`, `gatus-public`) |
| `secret-victoriametrics-auth.sops.yaml`, `secret-victorialogs-auth.sops.yaml`, `secret-vmauth-public.sops.yaml` | Secrets encrypted with SOPS (see the root README) |
