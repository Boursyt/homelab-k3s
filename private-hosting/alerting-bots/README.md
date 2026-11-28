# alerting-bots

Discord bot that receives vmalert alerts (`POST /api/v2/alerts`) and posts them to the channel of their `topic` label, plus a scheduler for release notices and the update reminder. Source: https://github.com/Boursyt/homelab-alerting-bots (image built by its CI into the GitLab registry, amd64 and arm64).

State in the database `alerting` of the NAS Postgres (role and database created by hand).

| File | Content |
|---|---|
| `namespace.yaml` | `alerting-bots` namespace |
| `deployment-alerting-bots-api.yaml` | webhook API, 2 replicas spread over the nodes |
| `deployment-alerting-bots-scheduler.yaml` | release notices and the update reminder (1 replica) |
| `service-alerting-bots.yaml` | Service used by vmalert |
| `secret-alerting-bots.sops.yaml` | Discord token, webhook token, database URL, GitLab and VictoriaMetrics read access (SOPS) |
