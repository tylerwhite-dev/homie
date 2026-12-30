# Homelab architecture

This is the planned LAN setup. The deployment checks at the end are still pending.

```mermaid
flowchart TD
    Internet --> Router["<b>Wi-Fi router</b><br/>DHCP / gateway"]
    Router -->|"Ethernet · DHCP reservation"| Infra["<b>Infra</b><br/>infra.local"]
    Router -->|"Ethernet · DHCP"| Homelab["<b>Homelab</b><br/>homelab.local"]
    Homelab -->|USB| DAS["<b>External storage</b><br/>USB SSD first · DAS / mergerfs planned"]
```

## Node layout

### Homelab

`homelab.local` uses Ethernet and DHCP. The plan is to run Debian 13 and OpenMediaVault 8 on amd64.

```mermaid
flowchart TD
    subgraph Homelab["<b>Homelab</b>"]
        Debian[Debian]
        OMV["<b>OpenMediaVault</b><br/>Web UI · Compose plugin<br/>SMB / NFS · SMART<br/>ext4 · mergerfs"]
        HostAvahi["Avahi / mDNS"]
        subgraph Docker["<b>Docker Engine + Docker Compose</b>"]
            direction LR
            InfraServices["<b>Infrastructure</b><br/>docker-mdns · Traefik"]
            Apps["<b>Applications</b><br/>Nextcloud · Forgejo<br/>Home Assistant · Syncthing"]
            Data["<b>Data</b><br/>PostgreSQL · Redis"]
            Access["<b>Remote access</b><br/>RustDesk OSS"]
        end
    end
```

|Component|Choice|
|---|---|
|OS|Debian|
|Server management|OpenMediaVault|
|Containerization|Docker Engine|
|Container configuration|Docker Compose|
|Container management|openmediavault-compose|
|mDNS|Avahi|
|Domain publication|docker-mdns|
|Reverse Proxy|Traefik|
|System drive|NVMe SSD|
|External storage|DAS|

#### Services

| Service             | Purpose                        | Runtime | Priority   |
| ------------------- | ------------------------------ | ------ | ----------- |
| OpenMediaVault      | NAS and server management      | Native | Core        |
| Avahi               | mDNS                           | Native | Core        |
| docker-mdns         | Domain publication             | Docker | Core        |
| Traefik             | Reverse Proxy                  | Docker | Core        |
| Nextcloud           | Cloud storage                  | Docker | Core        |
| Forgejo LTS         | Git server                     | Docker | Core        |
| Home Assistant      | Home automation                | Docker | Core        |
| Syncthing           | File synchronization           | Docker | Core        |
| PostgreSQL          | Databases                      | Docker | Core        |
| Redis               | Nextcloud caching              | Docker | Core        |
| RustDesk Server OSS | Remote access (hbbs + hbbr)    | Docker | Core        |
| Homepage            | Dashboard                      | Docker | Optional    |

OpenMediaVault will manage storage and Compose projects through the `openmediavault-compose` plugin. Cockpit, Dockge and Portainer are optional.

### Infra

`infra.local` uses Ethernet and a DHCP reservation. The plan is to run Raspberry Pi OS Lite (64-bit) on arm64. Both nodes use the main home network segment. Start with LAN access only.

| Service     | Purpose                        | Runtime     |
| ----------- | ------------------------------ | ----------- |
| Pi-hole     | DNS ad filtering               | Native      |
| Avahi       | mDNS                           | Native      |
| Uptime Kuma | Independent Homelab monitoring | Docker      |

## Network architecture

The router assigns LAN addresses through DHCP. Avahi publishes local names, docker-mdns registers container names, and Traefik routes web traffic.

```mermaid
flowchart TD
    Clients[Client devices] -->|"*.local · mDNS / UDP 5353"| Avahi
    Clients -->|"Internet domains · DNS / UDP 53"| Pihole
    subgraph Homelab["<b>Homelab</b>"]
        Avahi
        Mdns[docker-mdns] --> Avahi
        Docker[Docker Engine] -->|Docker events| Mdns
    end
    subgraph Infra["<b>Infra</b>"]
        Pihole[Pi-hole]
    end
    Pihole --> Upstream[Upstream DNS]
```

### Domain names

|Address|Service|
|---|---|
|`homelab.local`|Homelab, SSH|
|`homelab.local:21116`|RustDesk ID Server|
|`homelab.local:21117`|RustDesk Relay|
|`https://cloud.local`|Nextcloud Files, Calendar, Contacts and Photos|
|`git.local`|Forgejo|
|`ha.local`|Home Assistant|
|`sync.local`|Syncthing|
|`nas.local`|OpenMediaVault|
|`home.local`|Homepage|
|`infra.local/admin`|Pi-hole|
|`infra.local:3001`|Uptime Kuma|

### Adding a service

For web services, specify docker-mdns and Traefik labels in `compose.yaml`. RustDesk uses its own TCP/UDP protocols and connects directly through the host address.

The Forgejo example shows the labels. Use the [Forgejo guide](services/forgejo.md) to add the database.

```
services:
  forgejo:
    image: codeberg.org/forgejo/forgejo:15
    restart: unless-stopped

    volumes:
      - /srv/appdata/forgejo:/data

    networks:
      - proxy

    labels:
      docker-mdns.enable: "true"
      docker-mdns.host: "git.local"

      traefik.enable: "true"
      traefik.docker.network: "proxy"
      traefik.http.routers.forgejo.rule: "Host(`git.local`)"
      traefik.http.services.forgejo.loadbalancer.server.port: "3000"

networks:
  proxy:
    external: true
```

On container startup, docker-mdns reads the labels and publishes the name through Avahi. Traefik reads its labels and adds the route. The labels replace per-service scripts, systemd templates, event handlers and manual DNS entries.

## Docker networks

```mermaid
flowchart TD
    LAN[Home LAN] -->|"HTTP :80 · HTTPS :443"| Traefik
    subgraph Homelab["<b>Homelab</b>"]
        subgraph Proxy["<b>proxy network</b>"]
            Traefik --> Nextcloud
            Traefik --> Forgejo
            Traefik --> Syncthing
        end
        subgraph NextcloudBackend["<b>nextcloud_backend</b>"]
            NextcloudDB[PostgreSQL]
            Redis
        end
        Nextcloud --> NextcloudDB
        Nextcloud --> Redis
        subgraph ForgejoBackend["<b>forgejo_backend</b>"]
            ForgejoDB[PostgreSQL]
        end
        Forgejo --> ForgejoDB
        subgraph Host["<b>Host network</b>"]
            Mdns[docker-mdns]
            Avahi
            HA[Home Assistant]
            Files[SMB / NFS]
            RustDesk[RustDesk hbbs / hbbr]
        end
        Engine["<b>Docker Engine</b><br/>Embedded DNS · IPAM · bridge networks · port mapping"]
        Traefik -->|"Host route :8123"| HA
    end
```

| Network             | Purpose                                       |
| ------------------- | --------------------------------------------- |
| `proxy`             | Traefik and web applications                 |
| `nextcloud_backend` | Nextcloud, PostgreSQL, Redis                  |
| `forgejo_backend`   | Forgejo, PostgreSQL                           |
| `host`              | docker-mdns, RustDesk, Home Assistant on Homelab, Uptime Kuma on Infra |
| LAN                 | Physical devices                              |

Docker's internal DNS resolves container names even when their IP addresses change.

Move the OMV web interface to another port, such as 8080, so Traefik can listen on port 80. Add a Traefik route from `nas.local` to OMV on the host.

Nextcloud will use [LAN HTTPS with a private CA](services/nextcloud-https.md). Client trust and compatibility are pending verification. Use [the Nextcloud client guide](services/nextcloud-clients.md) to pilot migration from Google Drive, Calendar, Contacts and Photos.

SMB, SSH, RustDesk and Syncthing file transfers connect directly to their service ports.

## RustDesk remote access

RustDesk Server OSS runs on Homelab. The [RustDesk guide](services/rustdesk.md) covers the server and clients.

## Storage

Start with one ext4 SSD in a USB enclosure. Add the DAS and mergerfs pool later using the [storage guide](services/storage.md). OpenMediaVault manages the disks, which keep separate file systems and use no hardware RAID.

### Data placement

|Data|NVMe SSD|DAS|
|---|---|---|
|Debian / OMV|✓||
|Docker images|✓||
|Compose configurations|✓||
|PostgreSQL / Redis|✓||
|Git repositories|✓||
|Home Assistant database|✓||
|RustDesk keys and data|✓||
|Movies and TV shows||✓|
|Music||✓|
|Photos||✓|
|Nextcloud files||✓|
|Syncthing files||✓|
|Documents and archives||✓|

### Disk organization

For the DAS, use ext4 and mergerfs without RAID or SnapRAID. Add HDDs of different sizes as needed. mergerfs can extend the pool without rebuilding it.

If an HDD fails, its files are lost. Each remaining disk keeps its own file system.

### Directory structure

```
/srv/
├── compose/                  # NVMe
│   ├── traefik/
│   ├── docker-mdns/
│   ├── nextcloud/
│   ├── forgejo/
│   ├── homeassistant/
│   ├── syncthing/
│   └── rustdesk/
│
├── appdata/                  # NVMe
│   ├── nextcloud/
│   ├── postgres/
│   ├── redis/
│   ├── forgejo/
│   ├── homeassistant/
│   ├── syncthing/
│   └── rustdesk/
│
└── storage/                  # DAS / mergerfs
    ├── media/
    │   ├── movies/
    │   ├── tv/
    │   └── music/
    ├── cloud/
    ├── photos/
    ├── documents/
    ├── sync/
    └── archives/
```

OpenMediaVault assigns the mount points.

During initial setup, check the external mount before starting Nextcloud and Syncthing by hand. Repeat the check after reboot. Add automatic startup once you've tested that both services wait for the mount.

## Backup power (planned)

```mermaid
flowchart TD
    Mains[Utility power] --> UPS[UPS]
    UPS -->|Switched battery-backed group| Homelab[Homelab]
    UPS -->|Same group| DAS[DAS]
    UPS -->|Separate battery-backed outlet| Infra[Infra]
    UPS -. USB / NUT .-> Homelab
```

When the UPS is on battery and charge falls below 50%, Homelab will stop services, unmount the DAS, and shut down. The UPS will then cut power to the Homelab and DAS outlet group while keeping Infra powered.

See the [UPS deployment guide](services/ups.md) for hardware selection, wiring, NUT configuration, and commissioning.

## Pi-hole and local name resolution

Reserve Infra's address on the home router for Pi-hole. Clients resolve `git.local` and `cloud.local` through mDNS, so Homelab's local names keep working if Pi-hole stops. For internet names such as `google.com` and `github.com`, Pi-hole filters queries and forwards allowed ones to an upstream DNS resolver.

| Device                | IP assignment   |
| --------------------- | --------------- |
| Homelab               | DHCP            |
| Infra                 | DHCP reservation |
| Docker containers     | Automatic       |
| Client devices        | DHCP            |

## Failure scenarios

See the [service dependency graph](service-dependencies.md) for runtime requirements and client access paths.

| Event                   | Consequences                                             |
| ----------------------- | -------------------------------------------------------- |
| Homelab IP change       | Names remain available after mDNS updates                |
| Container recreation    | Traefik updates the route                                |
| Pi-hole outage          | Local services remain available                          |
| RustDesk hbbs failure   | New ID connections fail. Direct IP may work.      |
| RustDesk hbbr failure   | Direct P2P connections work. Relay connections fail.        |
| DAS disconnected        | Files on HDDs are unavailable                            |
| HDD failure             | Data on that disk is lost                                |
| NVMe failure            | Applications unavailable and their data at risk         |
| Router replacement      | Core services retain their names where mDNS is supported |

## Deployment plan

### Prepare Homelab

[Debian](services/debian.md), [OpenMediaVault](services/openmediavault.md), [OMV-Extras](services/omv-extras.md), [SSH](services/ssh.md).

### Container infrastructure

[Docker Engine and Compose](services/docker.md), [OMV Compose plugin](services/openmediavault-compose.md).

### Network infrastructure

[Router and DHCP](services/router.md), [Avahi](services/avahi.md), [docker-mdns](services/docker-mdns.md), [Traefik](services/traefik.md). Verify mDNS and DHCP address changes.

### Storage

[USB SSD and ext4, then DAS and mergerfs](services/storage.md), [SMB and NFS](services/smb-nfs.md).

### Backup power

Install and test backup power using the [UPS deployment guide](services/ups.md).

### Core applications

[Forgejo](services/forgejo.md), [Nextcloud](services/nextcloud.md), [PostgreSQL](services/postgresql.md), [Redis](services/redis.md), [Syncthing](services/syncthing.md), [RustDesk](services/rustdesk.md). Verify Nextcloud client access, RustDesk registration, P2P and relay. Add [Homepage](services/homepage.md) if desired.

### Home automation

[Home Assistant](services/home-assistant.md).

### Infra setup

[Raspberry Pi OS](services/infra.md), [Pi-hole](services/pi-hole.md), [Avahi](services/avahi.md), [Uptime Kuma](services/uptime-kuma.md). You can set up Infra before Homelab is ready.


## Technology stack

| Category                   | Choice             |
| -------------------------- | ------------------ |
| OS                         | Debian             |
| Server management          | OpenMediaVault     |
| Containerization           | Docker Engine      |
| Declarative configuration  | Docker Compose     |
| Container web UI           | OMV Compose Plugin |
| Local DNS                  | Avahi / mDNS       |
| Service Discovery          | docker-mdns        |
| Reverse Proxy              | Traefik            |
| Web service protocol       | HTTPS for Nextcloud, HTTP for other initial LAN routes |
| Remote access              | RustDesk Server OSS |
| IP assignment              | DHCP               |
| Ad blocking                | Pi-hole            |
| DAS                        | External storage   |
| File system                | ext4               |
| Disk pooling               | mergerfs           |
| File server                | SMB / NFS          |
| Cloud storage              | Nextcloud          |
| Git server                 | Forgejo LTS        |
| Synchronization            | Syncthing          |
| Home automation            | Home Assistant     |
| Databases                  | PostgreSQL + Redis |
| Monitoring                 | Uptime Kuma        |
| Configuration storage      | Git                |
| Backups                    | Not yet available  |


### Checks to run during deployment

- docker-mdns record updates when the physical interface's IP address changes.
- SMART passthrough and DAS disk connection stability.
- How storage-dependent containers behave if the DAS disconnects while running, and whether they stay stopped when the DAS is missing at startup.
- Client access to HTTP services, plus Nextcloud HTTPS trust, file sync, DAV sync and photo uploads on the intended platforms.
- RustDesk lookup of `homelab.local` on every client OS, including after a DHCP address change. Try the IP if the hostname fails.
- Direct P2P connections and fallback relay operation, with ports accessible only from the LAN.
