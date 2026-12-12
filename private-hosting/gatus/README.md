# Gatus

Status page with uptime checks of every app, service, node and host (status.lab).

| File | Content |
|---|---|
| `config/` | checks, one file per section, merged by Gatus |
| `deployment-gatus.yaml` | Gatus, history in the NAS Postgres |
| `service-gatus.yaml` | Service |
| `ingress-gatus.yaml` | `status.lab.theoboursy.fr` |
| `serviceaccount-gatus.yaml` | account used to check the Kubernetes API health |
| `secret-gatus-k8s-token.yaml` | token of that account |
| `secret-gatus-db.sops.yaml`, `secret-gatus-ntfy.sops.yaml` | Secrets encrypted with SOPS (see the root README) |
| `vmstaticscrape-gatus.yaml` | check results of the private Gatus (job `gatus`) |

Every check alerts on ntfy.sh (3 failures in a row, resolution after 2 successes). The topic is a secret: Secret `gatus-ntfy` (`topic`), SOPS-encrypted.
