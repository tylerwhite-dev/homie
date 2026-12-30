# Homelab maintenance

## Troubleshooting

From the repository root on the affected Linux host, run `bash maintenance/scripts/check-homelab.sh --help`. Check only the mounts and URLs relevant to that host. Use the same URLs from a LAN client to distinguish a server issue from client DNS or certificate trust.

| Symptom | First checks |
|---|---|
| A `.local` address fails | Try SSH or OMV by the reserved IP. Check Avahi, and for application aliases check docker-mdns and multicast from a second LAN client. [Avahi](../services/avahi.md#verify) · [docker-mdns](../services/docker-mdns/README.md#verify) |
| Traefik returns `502` | Check the backend's Compose status and whether it responds directly. Verify the route's alias on `proxy` or its host endpoint. [Traefik](../services/traefik/README.md#verify) |
| HTTPS works on one client | Check that the failing client trusts the private CA, uses the intended hostname and receives the expected leaf certificate. [LAN HTTPS](../services/nextcloud-https.md#install-trust-and-verify) |
| Application files disappear after reboot | Verify the exact storage mount and UUID, and all expected mergerfs branches. Keep writers stopped until the intended filesystem is confirmed. [Storage](../services/storage.md#starting-storage-dependent-projects) |
| Internet names fail while `.local` works | Query the configured Pi-hole IP from a LAN client and check its upstream resolver and the client's DHCP DNS settings. [Pi-hole](../services/pi-hole.md#start-and-verify) |
| Kuma reports a missed backup | Check the timer, the last unit result, and the repository destination. Inspect `journalctl -u homelab-files-backup.service` locally and compare with the latest recorded successful snapshot ID. [Backup commissioning](../backup/deployment.md#4-commission-and-hand-over) |

## Updating a service

1. Identify the exact Compose project, active image version, bind mounts and dependencies. Read the upstream upgrade instructions for the source and target versions, especially for application or database schema changes. Record the maintenance window and the version that can be restored.
2. Before updating, take and verify a recovery point for the service and its data dependencies. Record the snapshot ID, image tags and relevant configuration revision together. Confirm access to the repository independently of the service being updated. [Backup plan](../backup/README.md)
3. Use the project's existing OMV or Compose CLI workflow. Validate the changed configuration with `config --quiet`, update one project at a time, and check its application, storage and route using the [acceptance checklist](../services/agent-deployment/acceptance.md).
4. If the update fails, capture the failing check and stop the rollout. For a configuration or image-only failure, restore the previous settings if they remain compatible with the current data. If a database or file format changed, follow the upstream recovery instructions and restore the matching pre-upgrade database and files with the saved image. Verify on an isolated instance before switching clients back. [Replacement host recovery](../backup/README.md#recover-on-a-replacement-host)

## Read-only diagnostics

Run the [diagnostic script](scripts/check-homelab.sh) from the repository root on each Linux host you want to check. Run it from a LAN client as well when the issue concerns name resolution or HTTPS. The mount argument checks the exact mount point against the expected filesystem UUID. Repeat it for each ext4 branch behind a mergerfs pool. Use the public CA certificate on clients that need private CA trust.

```sh
bash maintenance/scripts/check-homelab.sh \
  --mount /srv/dev-disk-by-uuid-REPLACE_ME REPLACE_ME \
  --url http://nas.local/ \
  --ca /path/to/public-ca.pem --url https://cloud.local/status.php \
  --backup
```

`--backup` checks the [nightly file backup](../backup/file-backup.md#configure-the-job) unit and timer on Homelab. Validate snapshot contents separately using the repository and a test restore. Pass LAN URLs without credentials, query strings or fragments. The script reports status and Compose project paths, and exits nonzero when a requested check fails. It uses the current account's access to Docker and systemd.
