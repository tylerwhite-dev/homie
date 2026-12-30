# Syncthing

## Download and configure

Use the [official Syncthing image](https://github.com/syncthing/syncthing/blob/main/README-Docker.md). Use Syncthing for device-to-device folders that you keep separate from [Nextcloud](../nextcloud/README.md). In [OMV Compose](../openmediavault-compose.md), set the real `APPDATA` and `STORAGE_ROOT` paths and choose the service account's numerical `SYNCTHING_UID` and `SYNCTHING_GID`. Give that account write permission to its appdata directory and the `sync` directory on the SSD.

Copy [compose.yaml](compose.yaml) and [example.env](example.env) into the OMV Compose project directory. Save the filled template as the project's local `.env`.

## Start and pair

1. Confirm the [storage mount](../storage.md#starting-storage-dependent-projects) and start the project. Open `http://sync.local/` on the trusted LAN and set a GUI username and password before pairing.
2. Install Syncthing on Windows, macOS or Linux using the [upstream downloads](https://syncthing.net/downloads/). If you need a mobile client, try an app from the [community list](https://docs.syncthing.net/users/contrib.html) and check whether it syncs in the background on your device.
3. Exchange device IDs with a test client. On that client, set the Homelab device's address to `tcp://homelab.local:22000`. Disable global discovery, relays and NAT traversal on nodes intended to sync only at home. Bridge-mode local discovery is unnecessary with this explicit address.
4. Share a small folder with the server path under `/var/syncthing/data`. Accept the invitation on the client and choose its own sync directory.

## Verify

Create a disposable file and check it appears at both ends and on the SSD. Rename and delete the test file and confirm the behavior of the selected folder mode. Verify the connection is direct, then reboot with the SSD attached, check its mount, start the project from OMV, and confirm sync resumes. Keep important synced files covered by a separate backup.
