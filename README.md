# Homelab

The [architecture](architecture.md) covers the nodes, network, storage and deployment order. Each [service guide](services/) explains how to install the service, start it and check that it works.

## Deployment guides

| Area | Guides |
|---|---|
| Devices | [Home router and DHCP](services/router.md), [Debian on Homelab](services/debian.md), [Infra setup](services/infra.md), [SSH](services/ssh.md) |
| NAS and containers | [OpenMediaVault](services/openmediavault.md), [OMV-Extras](services/omv-extras.md), [Docker Engine and Compose](services/docker.md), [OMV Compose plugin](services/openmediavault-compose.md) |
| Network services | [Avahi](services/avahi.md), [docker-mdns](services/docker-mdns.md), [Traefik](services/traefik.md), [Pi-hole](services/pi-hole.md) |
| Storage and power | [USB SSD, ext4 and mergerfs](services/storage.md), [SMB and NFS](services/smb-nfs.md), [UPS](services/ups.md) |
| Files and groupware | [Nextcloud](services/nextcloud.md), [LAN HTTPS for cloud.local](services/nextcloud-https.md), [Files, calendars, contacts and photos](services/nextcloud-clients.md), [Syncthing](services/syncthing.md) |
| Application backends | [PostgreSQL](services/postgresql.md), [Redis](services/redis.md) |
| Applications | [Forgejo](services/forgejo.md), [Home Assistant](services/home-assistant.md), [RustDesk](services/rustdesk.md), [Homepage](services/homepage.md) |
| Monitoring | [Uptime Kuma](services/uptime-kuma.md) |
