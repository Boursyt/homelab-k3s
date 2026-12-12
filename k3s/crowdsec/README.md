# CrowdSec

CrowdSec LAPI, Traefik log agent and AppSec WAF (2 replicas) on amd64 OptiPlex nodes. Traefik connects via the vendored `crowdsec-bouncer-traefik-plugin` (`k3s/traefik/`) in fail-open detection mode.

| File | Content |
|---|---|
| `namespace.yaml` | `crowdsec` namespace |
| `helmrelease-crowdsec.yaml` | chart `crowdsec/crowdsec`, LAPI (NAS Postgres), agent (Traefik JSON logs), AppSec (2 replicas, `/public/` + `/private/`) |
| `secret-crowdsec-db.sops.yaml` | NAS PostgreSQL password (`DB_PASSWORD`), encrypted with SOPS |
| `secret-crowdsec-lapi.sops.yaml` | `csLapiSecret`, `registrationToken` and Traefik bouncer key (`bouncer-key-traefik`), encrypted with SOPS |

## Design notes

- **Detection mode first**: both AppSec profiles (`homelab/appsec-public` and `homelab/appsec-private`) evaluate rules out-of-band (`default_remediation: bypass`, `outofband_rules` only). Public LAPI bans apply only on `websecure-pub` (`crowdsec-pub`). Private traffic (`crowdsec-priv`) uses `crowdsecMode: appsec` so LAN/VPN IPs are never banned by the bouncer; `192.168.1.0/24`, `10.8.0.0/24` and `10.42.0.0/16` are also whitelisted in LAPI `profiles.yaml`, `capi_whitelists.yaml` and `s02-enrich`.
- **CAPI (Community API)**: disabled by default (`DISABLE_ONLINE_API: "true"` in `lapi.env`). No attack signals are shared with CrowdSec, and the CrowdSec Community Blocklist is not pulled. Set `DISABLE_ONLINE_API: "false"` to opt in.
- **SecurityContext exceptions**: the upstream `crowdsecurity/crowdsec` image runs as root (uid 0) because `docker_start.sh` writes `/etc/crowdsec` and `/var/lib/crowdsec`; all pods drop `ALL` capabilities with `allowPrivilegeEscalation: false` and `RuntimeDefault` seccomp, and the agent adds `DAC_READ_SEARCH` to read `/var/log/pods` on the host.

## Manual prerequisite (NAS PostgreSQL)

Create the `crowdsec` role and database on the private NAS Postgres before merging:

```sql
CREATE ROLE crowdsec LOGIN PASSWORD '<DB_PASSWORD>';
CREATE DATABASE crowdsec OWNER crowdsec;
REVOKE ALL ON DATABASE crowdsec FROM PUBLIC;
```

## Validation and test checklist

1. Render & schema check: `.gitlab/scripts/validate.sh`, `kubeconform`, `helm template` duplicate-env check, `kubectl apply --server-side --dry-run=server`.
2. Throwaway Traefik test (separate namespace, vendored plugin ConfigMap + fail-open middleware against a dummy backend, before rolling real Traefik): verify plugin loads offline without reaching `plugins.traefik.io`, fails open when LAPI/AppSec are unreachable, and passes normal requests and WebSockets.
3. Post-merge live tests:
   - Nextcloud login, upload and download (`cloud.lab.pub`).
   - Collabora document edit (`office.lab.pub`).
   - `git push` to `git.lab` and `docker push` to `registry.lab`.
   - WebSocket session on `code.lab`, `ha.lab`, `zigbee.lab`.
   - Fake ban of a test public IP (`kubectl exec -n crowdsec deploy/crowdsec-lapi -- cscli decisions add --ip 198.51.100.10 --duration 5m --type ban`), verify `403` via `websecure-pub`, then remove (`cscli decisions delete --ip 198.51.100.10`).
   - Scale LAPI to 0 temporarily (`kubectl scale -n crowdsec deploy/crowdsec-lapi --replicas=0`), verify public and private traffic still pass (fail-open), then restore to 1.

## Rollback

Disable the WAF on all routers in one git change without touching any app: remove the `middlewares:` lines under `ports.websecure.http` and `ports.websecure-pub.http` in `k3s/traefik/helmrelease-traefik.yaml`.

If Traefik pods fail to start after a plugin change:
1. Revert `k3s/traefik/helmrelease-traefik.yaml` on `main` (or temporarily remove `--experimental.localPlugins.crowdsec.*` / `middlewares` and `flux reconcile hr traefik -n kube-system`).
2. `maxSurge: 0` + `maxUnavailable: 1` + PDB `minAvailable: 1` keep one working Traefik pod serving traffic during a failed rollout.
