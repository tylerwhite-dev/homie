# **Homelab architecture overview**


```

                         +-------------------+
                         |     Internet      |
                         +---------+---------+
                                   |
                         +---------+---------+
                         |    Wi-Fi Router   |
                         |   DHCP / Gateway  |
                         +---------+---------+
                                   |
                 +-----------------+-----------------+
                 |                                   |
             Ethernet                            Ethernet
             Fixed IP                              DHCP
                 |                                   |
  +--------------+------------+    +-----------------+-----------------------+
  |            Infra            |    |                 Homelab                 |
  |        infra.local        |    |                                         |
  |                           |    |             homelab.local               |
  |                           |    |                                         |
  |                           |    |  Debian                                 |
  |  +---------------------+  |    |                                         |
  |  | Pi-hole             |  |    |  +-----------------------------------+  |
  |  | DNS / AdBlock       |  |    |  | OpenMediaVault                  |  |
  |  +---------------------+  |    |  |                                   |  |
  |                           |    |  | OMV Web UI   OMV Compose Plugin   |  |
  |  +---------------------+  |    |  | SMB / NFS    SMART                |  |
  |  | Avahi / mDNS        |  |    |  | ext4         mergerfs             |  |
  |  +---------------------+  |    |  +-----------------------------------+  |
  |                           |    |                                         |
  +---------------------------+    |  +-----------------------------------+  |
                                   |  | Avahi / mDNS                      |  |
                                   |  +-----------------------------------+  |
                                   |                                         |
                                   |  +-----------------------------------+  |
                                   |  | Docker Engine + Docker Compose    |  |
                                   |  |                                   |  |
                                   |  |  +-------------+ +-------------+  |  |
                                   |  |  | docker-mdns | |   Traefik   |  |  |
                                   |  |  +-------------+ +-------------+  |  |
                                   |  |                                   |  |
                                   |  |  +-------------+                  |  |
                                   |  |  |  Nextcloud  |                  |  |
                                   |  |  +-------------+                  |  |
                                   |  |  +-------------+ +-------------+  |  |
                                   |  |  |   Forgejo   | | Home Assist.|  |  |
                                   |  |  +-------------+ +-------------+  |  |
                                   |  |  +-------------+ +-------------+  |  |
                                   |  |  |  Syncthing  | | PostgreSQL  |  |  |
                                   |  |  +-------------+ +-------------+  |  |
                                   |  |  +-------------+ +-------------+  |  |
                                   |  |  |    Redis    | |RustDesk OSS |  |  |
                                   |  |  +-------------+ +-------------+  |  |
                                   |  +-----------------------------------+  |
                                   |                                         |
                                   |  +-----------------------------------+  |
                                   |  | NVMe SSD                          |  |
                                   |  | OS / Docker / Configs / AppData   |  |
                                   |  +-----------------------------------+  |
                                   |                                         |
                                   +-------------------+---------------------+
                                                       |
                                                   USB
                                                       |
                                   +-------------------+---------------------+
                                   |         External storage                |
                                   |                                         |
                                   |         ext4 / mergerfs disks          |
                                   |                                         |
                                   +-----------------------------------------+
```



# **Node layout**

## **Node 1 — Homelab**

**Homelab**

`homelab.local` · Ethernet · DHCP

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

### **Services**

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

OpenMediaVault will manage storage and Compose projects through the `openmediavault-compose` plugin. Installing Cockpit, Dockge, or Portainer separately is therefore optional.

## **Node 2 — Infra**

`infra.local` · Ethernet · fixed IP

| Service     | Purpose                        | Runtime     |
| ----------- | ------------------------------ | ----------- |
| Pi-hole     | DNS ad filtering               | Native      |
| Avahi       | mDNS                           | Native      |
| Uptime Kuma | Independent Homelab monitoring | Docker      |

# **Network architecture**

The planned setup uses:

**DHCP + Avahi + docker-mdns + Traefik.**

```
             +-----------------------------------------+
             |             Client Devices              |
             |                                         |
             +--------------------+--------------------+
                                  |
                 +----------------+----------------+
                 |                                 |
          Local resources                   Internet resources
            *.local                           *.com / *.org
                 |                                 |
            mDNS / UDP                        DNS / UDP
              5353                                53
                 |                                 |
                 v                                 v
     +-------------------------+       +-------------------------+
     |         Homelab         |       |          Infra          |
     |                         |       |                         |
     |  +-------------------+  |       |  +-------------------+  |
     |  |       Avahi       |  |       |  |      Pi-hole      |  |
     |  +---------+---------+  |       |  +---------+---------+  |
     |            ^            |       |            |            |
     |            |            |       +------------|------------+
     |  +---------+---------+  |                    |
     |  |    docker-mdns    |  |                    v
     |  +---------+---------+  |       +-------------------------+
     |            ^            |       |      Upstream DNS       |
     |            |            |       +-------------------------+
     |      Docker events      |
     |            |            |
     |  +---------+---------+  |
     |  |   Docker Engine   |  |
     |  +-------------------+  |
     |                         |
     +-------------------------+
```

### **Domain names**

|Address|Service|
|---|---|
|`homelab.local`|Homelab, SSH|
|`homelab.local:21116`|RustDesk ID Server|
|`homelab.local:21117`|RustDesk Relay|
|`cloud.local`|Nextcloud|
|`git.local`|Forgejo|
|`ha.local`|Home Assistant|
|`sync.local`|Syncthing|
|`nas.local`|OpenMediaVault|
|`home.local`|Homepage|
|`infra.local/admin`|Pi-hole|
|`infra.local:3001`|Uptime Kuma|

### **Adding a service**

For web services, specify docker-mdns and Traefik labels in `compose.yaml`. RustDesk uses its own TCP/UDP protocols and connects directly through the host address.

For example, for Forgejo:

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

This abbreviated example omits database configuration.

After the container starts, docker-mdns publishes its name through Avahi and Traefik creates a route automatically. Both projects support configuration through Docker labels.

GitHub+1

No separate scripts, systemd templates, event handlers, or manual DNS settings are needed for each service.

# **Docker networks**

```
                              HOME LAN
                                  |
                              HTTP :80
                                  |
 +--------------------------------+--------------------------------------+
 |                            Homelab                                     |
 |                                                                       |
 |  +-----------------------------------------------------------------+  |
 |  |                     proxy network                               |  |
 |  |                                                                 |  |
 |  |                       +-------------+                           |  |
 |  |                       |   Traefik   |                           |  |
 |  |                       +------+------+                           |  |
 |  |                              |                                  |  |
 |  |       +----------------------+----------+----------+            |  |
 |  |       |                      |          |          |            |  |
 |  |       v                      v          v          v            |  |
 |  |  +---------+            +---------+ +--------+ +---------+      |  |
 |  |  |Nextcloud|            | Forgejo | |   HA   | |Syncthing|      |  |
 |  |  +----+----+            +----+----+ +--------+ +---------+      |  |
 |  |       |                      |                                  |  |
 |  +-------|----------------------|----------------------------------+  |
 |          |                      |                                     |
 |          v                      v                                     |
 |  +----------------------+  +----------------------+                   |
 |  | nextcloud_backend    |  | forgejo_backend      |                   |
 |  |                      |  |                      |                   |
 |  |  +----------------+  |  |  +----------------+  |                   |
 |  |  |   PostgreSQL   |  |  |  |   PostgreSQL   |  |                   |
 |  |  +----------------+  |  |  +----------------+  |                   |
 |  |                      |  |                      |                   |
 |  |  +----------------+  |  |                      |                   |
 |  |  |     Redis      |  |  |                      |                   |
 |  |  +----------------+  |  |                      |                   |
 |  |                      |  |                      |                   |
 |  +----------------------+  +----------------------+                   |
 |                                                                       |
 |  +-----------------------------------------------------------------+  |
 |  |                      Host Network                               |  |
 |  |                                                                 |  |
 |  |   +-------------+    +-------------+    +-------------------+   |  |
 |  |   | docker-mdns |    |    Avahi    |    |    SMB / NFS      |   |  |
 |  |   +-------------+    +-------------+    +-------------------+   |  |
 |  |   +-------------------+                                         |  |
 |  |   | RustDesk hbbs/hbbr |                                         |  |
 |  |   +-------------------+                                         |  |
 |  |                                                                 |  |
 |  +-----------------------------------------------------------------+  |
 |                                                                       |
 |  +-----------------------------------------------------------------+  |
 |  |                       Docker Engine                             |  |
 |  |                                                                 |  |
 |  |   Embedded DNS / IPAM / Bridge Networks / Port Mapping          |  |
 |  +-----------------------------------------------------------------+  |
 |                                                                       |
 +-----------------------------------------------------------------------+
```

| Network             | Purpose                                       |
| ------------------- | --------------------------------------------- |
| `proxy`             | Traefik and web applications                 |
| `nextcloud_backend` | Nextcloud, PostgreSQL, Redis                  |
| `forgejo_backend`   | Forgejo, PostgreSQL                           |
| `host`              | docker-mdns, RustDesk, Home Assistant if needed |
| LAN                 | Physical devices                              |

Docker's internal DNS resolves container names automatically. Static IP addresses are not needed here either.

The OMV web interface will need to move to another port, such as 8080, to free port 80 for Traefik. A separate route to the host will be created for `nas.local`.

SMB, SSH, RustDesk, and Syncthing synchronization protocols use their respective ports directly, without the HTTP proxy.

# **RustDesk — remote access**

RustDesk Server OSS runs on Homelab. Server and client setup is described in the [RustDesk document](services/rustdesk.md).

# **Storage**

**External DAS storage**

Independent disks without hardware RAID. Storage is managed through OpenMediaVault.

### **Data placement**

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

### **Disk organization**

Start with **ext4 + mergerfs**, without RAID or SnapRAID.

mergerfs allows HDDs of different capacities to be added gradually without recreating the entire array.

If one HDD fails, the files on that disk are lost; the remaining disks retain independent file systems.

### **Directory structure**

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

The actual mount points will be determined by OpenMediaVault.

# **Pi-hole and infrastructure independence**

Pi-hole is hosted on Infra, which has the only fixed IP address among the servers. This meets Pi-hole's requirements.

It does not resolve local Homelab names.

**Local resources**

git.local, cloud.local

mDNS

**Homelab**

Independent of Pi-hole

**Internet resources**

google.com, github.com

Pi-hole

**Upstream DNS**

Ad filtering

| Device                | IP assignment   |
| --------------------- | --------------- |
| Homelab               | DHCP            |
| Infra                 | Fixed IP        |
| Docker containers     | Automatic       |
| Client devices        | DHCP            |



# **Failure scenarios**

| Event                   | Consequences                                             |
| ----------------------- | -------------------------------------------------------- |
| Homelab IP change       | Names remain available after mDNS updates                |
| Container recreation    | Traefik updates the route                                |
| Pi-hole outage          | Local services remain available                          |
| RustDesk hbbs failure   | New ID connections unavailable; direct IP may work      |
| RustDesk hbbr failure   | Direct P2P connections work; relay is unavailable        |
| DAS disconnected        | Files on HDDs are unavailable                            |
| HDD failure             | Data on that disk is lost                                |
| NVMe failure            | Applications unavailable and their data at risk         |
| Router replacement      | Core services retain their names where mDNS is supported |

# **Deployment plan**

## Prepare Homelab
Debian, OpenMediaVault, OMV-Extras, SSH.

## Container infrastructure
Docker Engine, Docker Compose, openmediavault-compose.

## Network infrastructure
Avahi, docker-mdns, Traefik. Verify mDNS and DHCP address changes.

## Storage
DAS, ext4, mergerfs, SMB / NFS.

## Core applications
Forgejo, Nextcloud, PostgreSQL, Redis, Syncthing, RustDesk Server OSS (hbbs + hbbr). Verify client registration, P2P, and relay.

## Home automation
Home Assistant

## Infra
Pi-hole, Avahi, Uptime Kuma.


# **Technology stack**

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
| Web service protocol       | HTTP               |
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


The following aspects of the proposed design still need to be verified during deployment:

- docker-mdns record updates when the physical interface's IP address changes.
- SMART passthrough and DAS disk connection stability.
- Correct container behavior when the DAS is disconnected.
- HTTP access to services from client applications.
- Resolution of `homelab.local` in RustDesk on all client operating systems, including after a DHCP address change; use the IP address for diagnostics if needed.
- Direct P2P connections and fallback relay operation, with ports accessible only from the LAN.

