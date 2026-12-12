# Private apps

One Flux `Kustomization` per directory of `private-hosting/`.

| File | Content |
|---|---|
| `kustomization-code-server.yaml` | `private-hosting/code-server`, after cert-manager, traefik, nfs |
| `kustomization-crowdsec-ui.yaml` | `private-hosting/crowdsec-ui`, after cert-manager, traefik, crowdsec |
| `kustomization-garage-ui.yaml` | `private-hosting/garage-ui`, after cert-manager, traefik |
| `kustomization-gatus.yaml` | `private-hosting/gatus`, after cert-manager, traefik, databases, metrics |
| `kustomization-gitea.yaml` | `private-hosting/gitea`, after cert-manager, traefik, databases, nfs |
| `kustomization-gitlab.yaml` | `private-hosting/gitlab`, no dependency (storage only for now) |
| `kustomization-glance.yaml` | `private-hosting/glance`, after cert-manager, traefik |
| `kustomization-headlamp.yaml` | `private-hosting/headlamp`, after cert-manager, traefik |
| `kustomization-homeassistant.yaml` | `private-hosting/homeassistant`, after cert-manager, traefik, databases, nfs |
| `kustomization-manyfold.yaml` | `private-hosting/manyfold`, after cert-manager, traefik, databases, nfs |
| `kustomization-nextcloud-users.yaml` | `private-hosting/nextcloud-users`, after cert-manager, traefik, nextcloud |
| `kustomization-openwebui.yaml` | `private-hosting/openwebui`, after cert-manager, traefik, databases, nfs |
| `kustomization-spoolman.yaml` | `private-hosting/spoolman`, after cert-manager, traefik, databases |
| `kustomization-unifi.yaml` | `private-hosting/unifi`, after cert-manager, traefik, nfs |
| `kustomization-zigbee.yaml` | `private-hosting/zigbee`, after cert-manager, traefik, nfs, devices |
