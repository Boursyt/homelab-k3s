# databases

In-cluster names for the three PostgreSQL instances on the NAS.

| File | Content |
|---|---|
| `namespace.yaml` | `databases` namespace |
| `service-postgres.yaml` | `postgres.databases.svc.cluster.local:5432`: private instance (through PgBouncer) |
| `endpointslice-postgres-nas.yaml` | points it to the NAS, port 5432 |
| `service-postgres-gitlab.yaml` | `postgres-gitlab.databases.svc.cluster.local:5432`: instance dedicated to GitLab (through PgBouncer) |
| `endpointslice-postgres-gitlab-nas.yaml` | points it to the NAS, port 5435 |
| `service-postgres-public.yaml` | `postgres-public.databases.svc.cluster.local:5432`: public instance, for public services only |
| `endpointslice-postgres-public-nas.yaml` | points it to the NAS, port 5433 |
| `secret-kibisis-postgres-admin.sops.yaml`, `secret-postgres-public-admin.sops.yaml` | Secrets encrypted with SOPS (see the root README) |
| `vmstaticscrape-postgres-nas.yaml` | scrape of the NAS PostgreSQL exporters |
| `vmstaticscrape-pgbouncer-nas.yaml` | scrape of the NAS PgBouncer exporters |
| `vmrule-databases.yaml` | alerts: connections, replication, pool saturation |
| `postgres.json` | Grafana dashboard: NAS PostgreSQL primary / replica and PgBouncer |
