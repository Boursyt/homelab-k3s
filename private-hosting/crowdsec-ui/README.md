# CrowdSec UI

Read-only web UI of the CrowdSec LAPI (`crowdsec.lab`), running `TheDuffman85/crowdsec-web-ui`: alerts with IP, scenario and AppSec context, decisions, statistics, LAPI metrics. No cloud account, no CAPI.

Stateless on purpose (`emptyDir`, UI read-only, no login, LAN only): the data is rebuilt from the LAPI, whose database is on the NAS Postgres. The app itself uses SQLite (user exception to the one-engine rule). Update check disabled; the NetworkPolicy only allows DNS and the LAPI.

| File | Content |
|---|---|
| `namespace.yaml` | `crowdsec-ui` namespace (PSA restricted) |
| `deployment-crowdsec-ui.yaml` | the UI (rootless image, read-only root filesystem) |
| `service-crowdsec-ui.yaml` | Service |
| `ingress-crowdsec-ui.yaml` | `crowdsec.lab.theoboursy.fr` |
| `networkpolicy-crowdsec-ui.yaml` | ingress from Traefik, egress to DNS and the CrowdSec LAPI only |
| `secret-crowdsec-ui.sops.yaml` | password of the LAPI machine `crowdsec-web-ui`, encrypted with SOPS |

## Manual step (after the first merge)

Register the machine in the LAPI (password read from the Secret, never printed):

```bash
kubectl exec -n crowdsec deploy/crowdsec-lapi -- cscli machines add crowdsec-web-ui -f /dev/null \
  --password "$(kubectl get secret -n crowdsec-ui crowdsec-ui -o jsonpath='{.data.lapi-password}' | base64 -d)"
```
