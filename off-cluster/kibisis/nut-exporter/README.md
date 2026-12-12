# nut-exporter

UPS metrics (battery, load, status) of the NAS: reads the local NUT server (`ups0`, port 3493), serves `:9199/ups_metrics?ups=ups0`, scraped by `k3s/hardware/vmstaticscrape-nut-nas.yaml`.

| File | Content |
|---|---|
| `compose.yaml` | nut_exporter |
