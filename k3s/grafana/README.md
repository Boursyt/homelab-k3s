# Grafana

Dashboards on VictoriaMetrics (grafana.lab).

| File | Content |
|---|---|
| `helmrelease-grafana.yaml` | Grafana chart, 2 replicas, database in the NAS Postgres |
| `dashboards/` | dashboards as ConfigMaps loaded by the Grafana sidecar (folder Homelab); `app-overview.json` (uid `homelab-app`, variables `namespace`, `service`, `check`) is the target of the alert links; `etcd.json` (uid `homelab-etcd`) and `ups.json` (uid `homelab-ups`) are generated; cert-manager (11001) and smartctl (20204) come from grafana.com |
| `secret-grafana-admin.sops.yaml`, `secret-grafana-db.sops.yaml` | Secrets encrypted with SOPS (see the root README) |
