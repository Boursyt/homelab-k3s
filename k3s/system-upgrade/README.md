# system-upgrade

Manual k3s upgrades, one node at a time (servers first, then agents), Sunday 04:30-06:00. The plans are **pinned** to a version (`spec.version`), so nothing upgrades by itself: the Discord bot announces a new release and reminds every second Sunday; to upgrade, take an etcd snapshot, change `version` in both plans in a merge request and merge it (the upgrade starts at the next window). Controller manifests are the upstream release files.

| File | Content |
|---|---|
| `plan-k3s-server.yaml` | upgrade plan of the servers |
| `plan-k3s-agent.yaml` | upgrade plan of the agents, after the servers |
| `crd-plans.yaml` | Plan CRD |
| `namespace.yaml` | `system-upgrade` namespace |
| `deployment-system-upgrade-controller.yaml` | controller |
| `configmap-default-controller-env.yaml` | controller settings |
| `serviceaccount-system-upgrade.yaml` | account of the controller and upgrade jobs |
| `role-*.yaml, clusterrole-*.yaml, rolebinding-*.yaml, clusterrolebinding-*.yaml` | permissions |
