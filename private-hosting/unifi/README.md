# unifi

UniFi Network Application (`unifi.lab.theoboursy.fr`), manages the UniFi hardware without the Ubiquiti cloud. Database: MongoDB on the NAS (`off-cluster/kibisis/mongodb/`).

10.6 is the last standalone release: newer versions need UniFi OS Server.

| File | Content |
|---|---|
| `namespace.yaml` | `unifi` namespace |
| `deployment-unifi.yaml` | the application (linuxserver image, amd64) |
| `service-unifi.yaml`, `ingress-unifi.yaml`, `serverstransport-unifi-self-signed.yaml` | web UI through Traefik (HTTPS backend) |
| `service-unifi-devices.yaml` | device ports on the VIP: inform 8080/TCP, STUN 3478/UDP, discovery 10001/UDP |
| `pv-nfs-unifi-unifi.yaml`, `pvc-unifi.yaml` | `/config` on the NAS (`/volume2/k3s/unifi/config`, uid 1000) |
| `secret-unifi-db.sops.yaml` | MongoDB password of the user `unifi` |

After the first setup:
- Settings → System → Advanced: **Inform Host** override = `192.168.1.200` (otherwise the devices get the pod IP).
- Enable the auto backup: the `.unf` files in `/config/data/backup/autobackup` are saved by restic with the other NFS data.
- A factory-reset device does not find the controller through the pod network: `ssh` into it, then `set-inform http://192.168.1.200:8080/inform`.
