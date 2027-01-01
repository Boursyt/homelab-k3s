# CrowdSec

CrowdSec LAPI, Traefik log agent and AppSec WAF (2 replicas). LAPI and AppSec run on amd64 OptiPlex nodes; the lightweight log agent runs as a DaemonSet on all nodes so Traefik scheduling stays untouched.

| File | Content |
|---|---|
| `namespace.yaml` | `crowdsec` namespace |
| `helmrelease-crowdsec.yaml` | chart `crowdsec/crowdsec`, LAPI (NAS Postgres), agent (Traefik JSON logs), AppSec (2 replicas, `/public/` + `/private/`) |
| `service-crowdsec-appsec-private.yaml` | Service for the private AppSec listener (:7423); the chart Service only exposes the public one (:7422), and two acquisitions cannot share a port |
| `secret-crowdsec-db.sops.yaml` | NAS PostgreSQL password (`DB_PASSWORD`), encrypted with SOPS |
| `secret-crowdsec-lapi.sops.yaml` | `csLapiSecret`, `registrationToken` and Traefik bouncer key (`bouncer-key-traefik`), encrypted with SOPS |
| `vmpodscrape-crowdsec.yaml` | scrape of LAPI, agents and AppSec (`:6060`) |
| `vmrule-crowdsec.yaml` | alerts: LAPI/AppSec down, bouncer errors |
| `crowdsec.json` | Grafana dashboard `homelab-crowdsec` |

## Design notes

- **Public: virtual patching blocks, the rest only observes.** `homelab/appsec-public` runs `vpatch-*` in-band (`default_remediation: ban`): a known exploit path (`/.env`, `.git/config`, WordPress, CVE paths) gets a 403 and the custom trigger scenario `homelab/appsec-block-ban` (`appsec.scenarios` in the HelmRelease) bans the IP at the first blocked request (progressive duration in `profiles.yaml`: `4h` → `24h` → `72h` → `168h` → `87600h` on the 5th offense, guarded by `GetActiveDecisionsCount == 0`, DB flush `90d` / `50000`), native CRS rules included (the hub `appsec-native` scenario alone waits for 5 events). The public bouncer refreshes its ban list every 15 s (`updateIntervalSeconds`), so a ban applies within ~15 s. The hub scenario `appsec-vpatch` is not enough: it has `capacity: 1` and `distinct: rule_name`, so it only fires when one IP hits two different rules within 60 s. Without in-band rules AppSec never bans: the hub `appsec-vpatch` scenario only reads `appsec-block` events, and the log scenarios (`http-probing` counts 404s, `http-sensitive-files` needs ~5 distinct paths in 5 s) miss a bot that tries one path per IP. The generic rules and the OWASP CRS (SQLi, XSS, traversal, LFI…) also block in-band, except on `cloud.lab.pub` and `office.lab.pub` (Nextcloud and Collabora: real users and a big legit surface), where the CRS stays out-of-band (alerts) and only `vpatch-*` and generic rules block. In 72 h of out-of-band data the CRS raised no alert on legit traffic. An allowlisted IP (`owner`) is skipped by AppSec: false positives only show for other visitors, so check the WAF alerts of `crowdsec.lab` after a change. `homelab/appsec-private` is out-of-band only (`crowdsecMode: appsec`: LAN/VPN IPs are never banned by the bouncer; `192.168.1.0/24`, `10.8.0.0/24` and `10.42.0.0/16` are also whitelisted in LAPI `profiles.yaml`, `capi_whitelists.yaml` and `s02-enrich`). Test from outside the LAN with `curl -s -o /dev/null -w '%{http_code}\n' https://cloud.lab.pub.theoboursy.fr/.env` (403, and your public IP is banned: `cscli decisions delete --ip <ip>` in the `crowdsec-lapi` pod). Rollback: `inband_rules` removed + `default_remediation: allow`.
- **Allowlist `owner` (by hand, not in git: public repo, dynamic IP)**: the owner's home public IP and trident's public IP, stored in the LAPI database (`cscli allowlists create owner …`, `cscli allowlists add owner <ip> -e 365d`). Home traffic to `*.lab.pub` and the public Gatus checks arrive with the home public IP (Livebox → trident), not a LAN address. Add the current IP again when it changes; away from home use the VPN (`10.8.0.0/24` is trusted).
- **Vendored Traefik plugin**: `k3s/traefik/configmap-crowdsec-plugin.yaml` ships `crowdsec-bouncer-traefik-plugin` v1.8.4 and is unpacked at boot by `busybox:1.38` (already used by `homeassistant`, `zigbee2mqtt`, `nextcloud`; Traefik itself is `FROM scratch`). Traefik memory limit is `512Mi` (Yaegi + 1 MiB body buffering) and AppSec is `768Mi` (OWASP CRS).
- **Agent log tailing**: Traefik logs are tailed through the `/var/log/containers` symlinks with `poll_without_inotify: true`, otherwise log rotation (5Mi, kubelet) silently stops the parsing until the agent restarts. Unknown AppSec actions and LAPI decision types are ignored (`remediationFallback: ignore`), never turned into a ban.
- **CAPI (Community API)**: disabled by default (`DISABLE_ONLINE_API: "true"` in `lapi.env`). No attack signals are shared with CrowdSec, and the CrowdSec Community Blocklist is not pulled. Set `DISABLE_ONLINE_API: "false"` to opt in.
- **Scheduling**: LAPI and AppSec run on `amd64` OptiPlex nodes only (`kubernetes.io/arch: amd64`). The `agent` DaemonSet runs multi-arch on all nodes so Traefik does not need an `amd64` `nodeSelector`.
- **SecurityContext exceptions**: the upstream `crowdsecurity/crowdsec` image runs as root (uid 0) because `docker_start.sh` writes `/etc/crowdsec` and `/var/lib/crowdsec`; all pods drop `ALL` capabilities with `allowPrivilegeEscalation: false` and `RuntimeDefault` seccomp, and the agent adds `DAC_READ_SEARCH` to read `/var/log/pods` on the host.

## Known log noise (checked 2026-12-12, harmless)

| Message | Where | Why |
|---|---|---|
| `conflicting id … for rule !` (hundreds at start) | AppSec | CRS rule ids collide when the rule sets are loaded; startup only, upstream noise |
| `no file matched pattern …/crs-plugins/*` | AppSec | no CRS plugin installed |
| `grok 'IP_WORKAROUND' already registred` | all | hub parsers define the same patterns twice |
| `local API is disabled because 'enable' is set to false`, `Exprhelpers loaded without database client` | agent, AppSec | they use the remote LAPI by design |
| `No matching files for pattern /var/log/containers/traefik-*` | agents | only the nodes running Traefik have a file to tail |
| `GeoLite2-City.mmdb`, `cloudflare_ips.txt`, `*_seo_bots.*` not found | LAPI | default hub items of the image whose data files are not downloaded; the LAPI has `DISABLE_AGENT=true` and parses no log |
| `downloading https://hub-data.crowdsec.net/…` | AppSec, agents | hub data fetched at start (no CAPI, no signal sent) |

Fixed instead of ignored: `cannot remove outband rule … when not in outband phase` (the CRS exclusion now only runs out-of-band), `default 'bypass' remediation` (now `allow`), symlink rotation warning (`poll_without_inotify`). Traefik: `aliasHeadersStrategy: delete`, explicit `encodedCharacters` (only `%00` is refused), version check disabled (Renovate follows releases).

## Manual prerequisite (NAS PostgreSQL)

Create the `crowdsec` role and database on the private NAS Postgres before merging:

```sql
CREATE ROLE crowdsec LOGIN PASSWORD '<DB_PASSWORD>';
CREATE DATABASE crowdsec OWNER crowdsec;
REVOKE ALL ON DATABASE crowdsec FROM PUBLIC;
```

## Validation and test checklist

1. Render & schema check: `.gitlab/scripts/validate.sh`, `kubeconform`, `helm template` duplicate-env check, `kubectl apply --server-side --dry-run=server`.
2. Throwaway Traefik test (separate namespace, vendored plugin ConfigMap + initContainer + real `kubernetescrd` provider + `@kubernetescrd` entrypoint middlewares): verify plugin loads offline without reaching `plugins.traefik.io`, fails open (`200 OK`) when LAPI/AppSec are unreachable, and skips excluded hosts.
3. Post-merge live verification:
   - `kubectl get pods -n crowdsec` and `kubectl top pod -n crowdsec` (check AppSec memory with CRS against `768Mi`) and `kubectl top pod -n kube-system -l app.kubernetes.io/name=traefik` (against `512Mi`).
   - `kubectl exec -n crowdsec deploy/crowdsec-lapi -- wget -qO- http://127.0.0.1:6060/metrics | grep -E '^cs_(lapi_bouncer|active_decisions)'`
   - `kubectl exec -n crowdsec deploy/crowdsec-appsec -- wget -qO- http://127.0.0.1:6060/metrics | grep -E '^cs_appsec_'`
   - Nextcloud login, upload and download (`cloud.lab.pub`).
   - Collabora document edit (`office.lab.pub`).
   - `git push` to `git.lab` and `docker push` to `registry.lab`.
   - WebSocket session on `code.lab`, `ha.lab`, `zigbee.lab`.
   - Fake ban of a test public IP (`kubectl exec -n crowdsec deploy/crowdsec-lapi -- cscli decisions add --ip 198.51.100.10 --duration 5m --type ban`), verify `403` via `websecure-pub`, then remove (`cscli decisions delete --ip 198.51.100.10`).
   - Scale LAPI to 0 temporarily (`kubectl scale -n crowdsec deploy/crowdsec-lapi --replicas=0`), verify public and private traffic still pass (fail-open), then restore to 1.

## Rollback

### Normal git rollback (Traefik healthy)
Remove the `middlewares:` lines under `ports.websecure.http` and `ports.websecure-pub.http` in `k3s/traefik/helmrelease-traefik.yaml` without touching any app.

### Break-glass rollback (no `git.lab` required)
If Traefik fails to start, `git.lab.theoboursy.fr` web UI is unreachable (though the Kubernetes API on VIP `192.168.1.200:6443` remains up). Roll back Traefik directly via `flux` and `helm` (`maxSurge: 0` + `maxUnavailable: 1` + PDB `minAvailable: 1` also preserve one healthy pod during a failed rollout):

```bash
flux suspend hr traefik -n kube-system
helm history traefik -n kube-system
helm rollback traefik <PREVIOUS_REVISION> -n kube-system
kubectl -n kube-system rollout status deploy/traefik
```

Once `git.lab` is back and the fix is merged on `main`, resume Flux management:

```bash
flux resume hr traefik -n kube-system
flux reconcile hr traefik -n kube-system --with-source
```
