# Homelab

The [architecture](architecture.md) covers the nodes, network, storage and deployment order. Each [service guide](services/) explains how to install the service, start it and check that it works.

For an agent-led deployment, use the [agent deployment guide](services/agent-deployment/README.md) to gather local inputs, run the projects in order and verify each service.

## Deployment guides

| Area | Guides |
|---|---|
| Devices | [Home router and DHCP](services/router.md), [Debian on Homelab](services/debian.md), [Infra setup](services/infra.md), [SSH](services/ssh.md) |
| NAS and containers | [OpenMediaVault](services/openmediavault.md), [OMV-Extras](services/omv-extras.md), [Docker Engine and Compose](services/docker.md), [OMV Compose plugin](services/openmediavault-compose.md) |
| Network services | [Avahi](services/avahi.md), [docker-mdns](services/docker-mdns/README.md), [Traefik](services/traefik/README.md), [Pi-hole](services/pi-hole.md) |
| Storage and power | [USB SSD, ext4 and mergerfs](services/storage.md), [SMB and NFS](services/smb-nfs.md), [UPS](services/ups.md) |
| Files and groupware | [Nextcloud](services/nextcloud/README.md), [LAN HTTPS for cloud.local](services/nextcloud-https.md), [Files, calendars, contacts and photos](services/nextcloud-clients.md), [Syncthing](services/syncthing/README.md) |
| Photos and media | [Immich](services/immich/README.md), [Jellyfin](services/jellyfin/README.md) |
| Application backends | [PostgreSQL](services/postgresql.md), [Redis](services/redis.md) |
| Applications | [Forgejo](services/forgejo/README.md), [Home Assistant](services/home-assistant/README.md), [RustDesk](services/rustdesk/README.md), [Homepage](services/homepage/README.md) |
| Monitoring | [Uptime Kuma](services/uptime-kuma/README.md) |

## Maintenance

Use the [maintenance guide](maintenance/README.md) for troubleshooting, read-only diagnostics and upgrades. The [backup guide](backup/README.md) covers the restic job and recovery.
