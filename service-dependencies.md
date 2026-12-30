# Service dependencies

Each arrow goes from a requirement to the service that needs it. See the [deployment plan](architecture.md#deployment-plan) for the setup order.

```mermaid
flowchart LR
    subgraph Homelab["Homelab"]
        DockerH["Docker Engine"]
        Avahi["Avahi"]
        SSD["Mounted USB SSD"]
        Mdns["docker-mdns"]
        PGNext["PostgreSQL for Nextcloud"]
        PGForge["PostgreSQL for Forgejo"]
        Shares["SMB / NFS shares on SSD"]

        DockerH --> Nextcloud
        DockerH --> Forgejo
        DockerH --> Immich
        DockerH --> Jellyfin
        DockerH --> Traefik
        DockerH --> Mdns
        DockerH --> PGNext
        DockerH --> PGForge
        DockerH --> Redis
        DockerH --> HA["Home Assistant"]
        DockerH --> Syncthing
        DockerH --> RustDesk
        DockerH --> Homepage

        Avahi --> Mdns
        PGNext --> Nextcloud
        Redis --> Nextcloud
        PGForge --> Forgejo
        DockerH --> PGImmich["PostgreSQL for Immich"]
        DockerH --> Valkey["Valkey for Immich"]
        PGImmich --> Immich
        Valkey --> Immich
        DockerH --> ImmichML["Immich machine learning"]

        SSD --> Nextcloud
        SSD --> Syncthing
        SSD --> Immich
        SSD --> Jellyfin
        SSD --> Shares
    end

    subgraph Infra["Infra"]
        DockerI["Docker Engine"] --> Kuma["Uptime Kuma"]
        PiHole["Pi-hole"]
        AvahiI["Avahi"]
    end
```

[Nextcloud](services/nextcloud/README.md) and [Forgejo](services/forgejo/README.md) both run in Docker on Homelab. Nextcloud waits for PostgreSQL and Redis to pass their health checks. Forgejo waits for its own PostgreSQL instance. During initial setup, [check the mount](services/storage.md#starting-storage-dependent-projects) before starting Nextcloud, Syncthing, Immich or Jellyfin. Immich uses its own database and cache. Its machine-learning service supports features such as face recognition and contextual search.

## Client access

- Homelab web aliases such as `git.local` need Avahi and docker-mdns for name resolution and Traefik for HTTP routing. `cloud.local` and `photos.local` also need [HTTPS and client trust in the private CA](services/nextcloud-https.md).
- RustDesk and Syncthing transfers use their own ports. Clients configured with a `.local` address use mDNS. Try Homelab's current IP if the name fails.
- Infra's Avahi publishes `infra.local`. You can also reach Pi-hole and Uptime Kuma at Infra's reserved LAN IP. If Homelab is up, its reserved IP gives direct access to SSH and OMV.

## Failure impact

- Clients that use only Pi-hole for DNS lose internet name resolution when Pi-hole stops. Local mDNS resolution continues on reachable nodes.
- If Homelab goes offline, Pi-hole and Uptime Kuma can continue running on Infra. Kuma's Homelab monitors report the outage.
- If the USB SSD is unavailable, Nextcloud files, Syncthing folders, the Immich library, Jellyfin media and shares on that SSD are unavailable. Forgejo and Home Assistant keep their application data on NVMe.
