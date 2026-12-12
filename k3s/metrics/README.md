# Metrics and logs

Collection of every metric into VictoriaMetrics and every pod log into VictoriaLogs, both on the NAS (no Prometheus, no Loki).

vmagent and vmalert select every scrape and rule of every namespace: an app puts its own `VMPodScrape` / `VMRule` and dashboard in its directory, and its Flux Kustomization depends on `metrics` (the CRDs come from the operator). Only what has no owner stays here.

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
| `vmalert-vmalert.yaml` | evaluates the recording rules the Kubernetes dashboards need; its alerts go to the Discord bot (`alerting-bots`, bearer token Secret `alerting-bots-webhook`) |
| `*-vmauth-public.yaml` | read-only VictoriaMetrics proxy for the public Glance: query endpoints only, reachable only from `glance-public` |
| `vmrule-homelab.yaml`, `vmrule-apps.yaml`, `vmrule-platform.yaml` | generic alerts (nodes, Flux, crash loops, OOM, resources, apps, etcd) with a `topic` label used by the Discord bot to pick the channel and a Grafana `dashboard` link. App and hardware alerts live with their app |
| `vmstaticscrape-etcd.yaml`, `vmstaticscrape-node-exporter.yaml` | etcd (`:2381`, `etcd-expose-metrics` in the server configs) and node-exporters |
| `etcd.json`, `flux-cluster.json`, `flux-control-plane.json` | Grafana dashboards: etcd; Flux objects and controllers from [fluxcd/flux2-monitoring-example](https://github.com/fluxcd/flux2-monitoring-example) (commit 7ab65dc). The Flux scrape stays here: the `flux` Kustomization creates `metrics`, so it cannot depend on it |
| `secret-victoriametrics-auth.sops.yaml`, `secret-victorialogs-auth.sops.yaml`, `secret-vmauth-public.sops.yaml` | Secrets encrypted with SOPS (see the root README) |
