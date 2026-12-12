# cert-manager

TLS: two wildcard Let's Encrypt certificates (DNS-01 on Google Cloud DNS) used by Traefik.

| File | Content |
|---|---|
| `namespace.yaml` | `cert-manager` namespace |
| `helmrelease-cert-manager.yaml` | cert-manager chart |
| `clusterissuer-letsencrypt-prod.yaml` | Let's Encrypt production issuer |
| `clusterissuer-letsencrypt-staging.yaml` | Let's Encrypt staging issuer (tests) |
| `certificate-lab-wildcard.yaml` | `lab.theoboursy.fr` + `*.lab.theoboursy.fr` |
| `certificate-lab-pub-wildcard.yaml` | `lab.pub.theoboursy.fr` + `*.lab.pub.theoboursy.fr` (public services) |
| `tlsoption-default.yaml` | strict SNI (no handshake without a matching certificate) and TLS 1.2 minimum, for every router |
| `tlsstore-default.yaml` | both wildcards listed for SNI matching (required by `sniStrict`), private one also the default certificate |
| `secret-clouddns-key.sops.yaml` | Secrets encrypted with SOPS (see the root README) |
| `vmservicescrape-cert-manager.yaml` | cert-manager metrics |
| `vmrule-cert-manager.yaml` | alerts: certificate expiry and failed renewals |

No ACME email: Let's Encrypt no longer sends expiry emails, and expiry is watched by Gatus (certificate older than 14 days before expiry = alert).
