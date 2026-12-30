# Syncthing

## Download and configure

Use the [official Syncthing image](https://github.com/syncthing/syncthing/blob/main/README-Docker.md). Use Syncthing for device-to-device folders that you keep separate from [Nextcloud](nextcloud.md). In [OMV Compose](openmediavault-compose.md), set the real `APPDATA` and `STORAGE_ROOT` paths and choose the service account's numerical `SYNCTHING_UID` and `SYNCTHING_GID`. Give that account write permission to its appdata directory and the `sync` directory on the SSD.

```yaml
services:
  syncthing:
    image: syncthing/syncthing:latest
    restart: "no"
    environment:
      PUID: "${SYNCTHING_UID:?set the service user ID}"
      PGID: "${SYNCTHING_GID:?set the service group ID}"
    ports:
      - "22000:22000/tcp"
      - "22000:22000/udp"
    volumes:
      - "${APPDATA:?set the NVMe appdata path}/syncthing:/var/syncthing"
      - type: bind
        source: "${STORAGE_ROOT:?set the verified mount path}/sync"
        target: /var/syncthing/data
        bind:
          create_host_path: false
    networks: [proxy]
    labels:
      docker-mdns.enable: "true"
      docker-mdns.host: "sync.local"
      traefik.enable: "true"
      traefik.docker.network: "proxy"
      traefik.http.routers.syncthing.rule: "Host(`sync.local`)"
      traefik.http.services.syncthing.loadbalancer.server.port: "8384"
networks:
  proxy:
    external: true
```

## Start and pair

1. Confirm the [storage mount](storage.md#starting-storage-dependent-projects) and start the project. Open `http://sync.local/` on the trusted LAN and set a GUI username and password before pairing.
2. Install Syncthing on Windows, macOS or Linux using the [upstream downloads](https://syncthing.net/downloads/). If you need a mobile client, try an app from the [community list](https://docs.syncthing.net/users/contrib.html) and check whether it syncs in the background on your device.
3. Exchange device IDs with a test client. On that client, set the Homelab device's address to `tcp://homelab.local:22000`. Disable global discovery, relays and NAT traversal on nodes intended to sync only at home. Bridge-mode local discovery is unnecessary with this explicit address.
4. Share a small folder with the server path under `/var/syncthing/data`. Accept the invitation on the client and choose its own sync directory.

## Verify

Create a disposable file and check it appears at both ends and on the SSD. Rename and delete the test file and confirm the behavior of the selected folder mode. Verify the connection is direct, then reboot with the SSD attached, check its mount, start the project from OMV, and confirm sync resumes. Keep important synced files covered by a separate backup.
