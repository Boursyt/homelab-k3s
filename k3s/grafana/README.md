# Grafana

Dashboards on VictoriaMetrics (grafana.lab).

| File | Content |
|---|---|
| `helmrelease-grafana.yaml` | Grafana chart, 2 replicas, database in the NAS Postgres |
| `dashboards/` | dashboards as ConfigMaps loaded by the Grafana sidecar (folder Homelab); `app-overview.json` (uid `homelab-app`, variables `namespace`, `service`, `check`) is the target of the alert links |
| `secret-grafana-admin.sops.yaml`, `secret-grafana-db.sops.yaml` | Secrets encrypted with SOPS (see the root README) |
