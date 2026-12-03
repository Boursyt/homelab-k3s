# k3s nodes

Host configuration of the nodes, applied every 5 minutes by the `node-config` DaemonSet (Flux), one node at a time. `DRY_RUN` `"1"` (daemonset) only reports: `kubectl -n node-config logs ds/node-config`. Network setup, packages upgrades, k3s install and k3s restarts stay manual. Servers: the 3 OptiPlex; agents: the 4 Pis.

| File | Content |
|---|---|
| `daemonset-node-config.yaml`, `namespace.yaml`, `serviceaccount-*`, `clusterrole*` | the DaemonSet (privileged) and its right to remove the node taint |
| `kustomization.yaml` | builds the ConfigMap from the files below |
| `apply.sh`, `run.sh` | idempotent apply on the host, and the loop |
| `journald/`, `log2ram/` | persistent journal capped at 40M, log2ram (Pis) |
| `wireguard/wg0-<node>.conf` | WireGuard of each node (private keys stay on the node; applied at its next restart) |
| `systemd/data-mounts.conf` | k3s waits for the data mounts (OptiPlex) |
| `config-labrys.yaml`, `config-doru.yaml`, `config-xiphos.yaml` | `/etc/rancher/k3s/config.yaml` of the servers (OptiPlex, embedded etcd, snapshots to GCS) |
| `config-aegis.yaml`, `config-keraunos.yaml`, `config-bident.yaml`, `config-harpe.yaml` | `/etc/rancher/k3s/config.yaml` of the agents (Pis) |
| `sysctl/bbr.conf`, `sysctl/90-bbr.conf` | BBR congestion control: `/etc/modules-load.d/` and `/etc/sysctl.d/`, on all nodes and the NAS. Pods get it when they are recreated |
| `systemd/reap-unknown-pods.*` | deletes pods left by a reboot (Unknown, or Failed before a device plugin was ready), on all nodes (every server) |

Install: `curl -sfL https://get.k3s.io | sudo INSTALL_K3S_VERSION=<cluster version> sh -s - server` (or `agent`), after copying the config and `/etc/rancher/k3s/cluster-token`. For a node added to a running cluster, append `--node-taint homelab/unconfigured=true:NoSchedule`: it takes no pods until `node-config` has applied (only with `DRY_RUN` `"0"`). Never on the first node of a rebuild (Flux could not start).
