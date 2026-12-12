# Garage UI

Web UI of the Garage S3 storage of the NAS (s3.lab), running `noooste/garage-ui`. Talks to the admin API (`192.168.1.210:3903`) with the admin token; stateless Ed25519 JWT sessions allow multiple replicas.

| File | Content |
|---|---|
| `namespace.yaml` | `garage-ui` namespace (PSA restricted) |
| `deployment-garage-ui.yaml` | Garage Web UI (2 replicas) |
| `service-garage-ui.yaml` | Service |
| `ingress-garage-ui.yaml` | `s3.lab.theoboursy.fr` |
| `secret-garage-ui.sops.yaml` | admin token, UI password and JWT signing key, encrypted with SOPS |
