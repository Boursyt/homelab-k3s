# doco-cd (trident)

Deploys the Docker stacks of this VPS from git: every 3 minutes it reads `main` of the public GitLab.com mirror (no token) and applies `.doco-cd.trident.yml` (target `trident`). Same tool as on the NAS, with no secrets here.
It holds the Docker socket, so it is root-equivalent on this host: it only reads this repository, whose `main` is protected (merge request + pipeline).
The `host` stack is a privileged one-shot container that applies the host files (see `../host/`).

| File | Content |
|---|---|
| `compose.yaml` | doco-cd container (Docker socket, data folder). Update by hand: `docker compose up -d` in `~/doco-cd` |
