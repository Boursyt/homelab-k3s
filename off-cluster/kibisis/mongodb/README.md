# MongoDB

Only for the UniFi Network Application (`private-hosting/unifi/`), which cannot use PostgreSQL. Port `192.168.1.210:27017`, password authentication, no TLS (LAN only).

| File | Content |
|---|---|
| `compose.yaml` | MongoDB 8.0 (newest version the UniFi image supports), data in `/volume2/stacks/mongodb/data` |
| `init-unifi.js` | creates the `unifi` user on the first start |
| `secrets.env` | root and `unifi` passwords (SOPS). The `unifi` one is also in `private-hosting/unifi/secret-unifi-db.sops.yaml` |

A password change here is not applied to an existing database: change it with `mongosh` too.
No database dump: the backups are the UniFi autobackup files (`private-hosting/unifi/`).
