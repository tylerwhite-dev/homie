# Homelab setup checklist

## Before deployment

Fill in the placeholders for the components you want to deploy. Give the agent a local copy with your answers. Leave technical values such as interfaces, mount paths, UUIDs and current image versions for the agent to discover unless you already know them. Mark out-of-scope sections as skipped and tick a step only after it has passed. Store passwords, tokens and private keys separately and share only their storage references.

| Operator input | Value to fill in |
|---|---|
| Scope and existing state | `<services to deploy now; fresh install, existing setup, or migration for each>` |
| Administrative access | `<SSH targets and login names, approved key references, and physical or console access if needed>` |
| Timing | `<time zone and approved maintenance window for restarts or application pauses>` |
| LAN and test clients | `<router access method if changes are needed; computers, phones and other clients available for testing>` |
| OS and data disks | `<physical disk to use for each selected installation or data role; existing data to preserve>` |
| Backups | `<USB or SFTP destination, data that must be protected, offline destination and rotation owner>` |
| Notifications | `<Uptime Kuma notification channel and recipient, if monitoring is selected>` |

## Deployment inventories

- [ ] Copy the [service inventory](services/agent-deployment/inventory.example.yaml) outside this repository. Add the selected services and operator decisions. Have the agent fill in verified node, network, storage and image details during discovery.
- [ ] If backups are in scope, copy the [backup inventory](backup/inventory.example.yaml) outside this repository. Add the destination choice, backup sets and maintenance window. Have the agent fill in verified repository identity, source paths and secret-file references.
- [ ] Review the [architecture](architecture.md#deployment-plan), [agent deployment order](services/agent-deployment/README.md#deployment-order) and [acceptance checks](services/agent-deployment/acceptance.md) for the selected scope.

## Hosts and network

### Router and DHCP

Operator input if changing reservations or DNS — `<preferred reserved addresses, if any; permission and timing for a LAN-wide DNS change>`.

- [ ] Record the current DHCP pool, gateway and DNS settings. Reserve the selected hosts' addresses by their verified Ethernet MACs. Confirm leases and direct access by IP. [Router guide](services/router.md)
- [ ] If using Pi-hole for the LAN, pass its single-client test before advertising it through DHCP. Renew a client lease, confirm DNS and record how to restore the previous settings. [Router verification](services/router.md#verify)

### Debian on Homelab

- [ ] For an existing host, record its OS, architecture and root disk. For a fresh install, verify the installer checksum and confirmed target NVMe before installing with hostname `homelab` and SSH enabled. [Debian guide](services/debian.md)
- [ ] Boot from the intended disk and verify LAN access and console access. [Host preparation](services/agent-deployment/bootstrap.md#obtain-access)

### Infra host

- [ ] Configure or verify the `infra` hostname, Ethernet reservation and administrator access. Confirm the OS, architecture and storage before adding Pi-hole or Kuma. [Infra guide](services/infra.md)

### SSH

- [ ] Verify each selected host's SSH key through a trusted channel. Confirm key login and sudo over the reserved IP. Check hostname access after Avahi is running. [SSH guide](services/ssh.md)

### Avahi

- [ ] Start `avahi-daemon` on each selected node. From another LAN device, confirm `homelab.local` and `infra.local` resolve to the intended addresses for the nodes that are in scope. [Avahi guide](services/avahi.md)

### Pi-hole

Operator input — `<preferred upstream DNS resolver or delegate the choice to the agent; test client>`.

- [ ] Verify the reserved Infra address and port availability. Install Pi-hole, configure Ethernet and the upstream resolver, and keep DHCP on the router. [Pi-hole guide](services/pi-hole.md)
- [ ] From one LAN client, verify a permitted query, a blocked query and access to the admin page. Confirm the queries appear in the log before any router-wide change. [Pi-hole verification](services/pi-hole.md#start-and-verify)

## NAS and container infrastructure

### OpenMediaVault and OMV-Extras

- [ ] Install or verify OMV on Homelab. Move its web interface to port 8080 and confirm direct LAN access by reserved IP. [OpenMediaVault guide](services/openmediavault.md)
- [ ] Install or verify OMV-Extras and enable the documented Docker repository. [OMV-Extras guide](services/omv-extras.md)

### Docker Engine and Compose

- [ ] Install or verify Docker Engine and Compose on each selected container host. Check the engine, Compose version and a disposable container. [Docker guide](services/docker.md)
- [ ] On Homelab, install or verify the OMV Compose plugin and record its actual project directory on NVMe. For existing projects, confirm the project identity before applying changes. [OMV Compose guide](services/openmediavault-compose.md)

### Application storage

Operator input — `<initial USB SSD or existing DAS/pool; directories to keep or migrate>`.

- [ ] Identify each disk and verify its mount, filesystem identity and permissions. Create service directories on the verified filesystem and test writes with disposable data. [Storage guide](services/storage.md)
- [ ] Check that storage-dependent projects stay stopped when the expected filesystem is missing. If mergerfs is selected, verify the pool and each branch before switching any service paths. [Startup checks](services/storage.md#starting-storage-dependent-projects) · [mergerfs migration](services/storage.md#later-add-the-das-and-mergerfs)

### SMB and NFS

Operator input — `<shares, allowed users or clients, and read/write or read-only access for each>`.

- [ ] Enable the selected protocols in OMV and export only the intended directories with the selected permissions. Keep Nextcloud's private data directory outside the shares. [SMB and NFS guide](services/smb-nfs.md)
- [ ] Verify reads, permitted writes and denied writes from an intended client with a disposable file.

### UPS and NUT

Operator input if selected — `<UPS model and outlet mapping; approved commissioning window>`.

- [ ] Confirm hardware and driver support, verify telemetry and test outlet behavior with test loads. [UPS guide](services/ups.md)
- [ ] Test shutdown order, DAS unmount and restart after power returns. Enable automatic outlet switching only after the hardware and failure checks pass. [Commissioning checks](services/ups.md#commission-and-verify)

### docker-mdns

- [ ] With Docker and Avahi available, configure the publisher for Homelab's verified LAN interface and start it. Confirm logs show access to Docker and Avahi. [docker-mdns guide](services/docker-mdns/README.md)
- [ ] After Traefik starts, verify `nas.local` resolves to Homelab from another LAN device.

### Traefik

- [ ] Prepare or verify the shared `proxy` network and its reserved Traefik address. Start Traefik with the OMV route and record the actual address and image version in the [service inventory](services/agent-deployment/inventory.example.yaml). [Traefik guide](services/traefik/README.md)
- [ ] Verify `nas.local` from a LAN client. Enable each application route when the corresponding backend is available and check it by hostname. [Route guide](services/traefik/README.md#enable-routes)

### LAN HTTPS

Operator input if using Nextcloud or Immich — `<trusted computer for issuing certificates; phones and computers that need certificate trust>`.

- [ ] Use the private CA to issue certificates for the selected `cloud.local` and `photos.local` routes. Install the leaf certificate and key in Traefik and keep a protected CA backup. [LAN HTTPS guide](services/nextcloud-https.md)
- [ ] Trust the public CA certificate on the intended clients and verify HTTPS with certificate validation enabled. [Client trust checks](services/nextcloud-https.md#install-trust-and-verify)

## Applications and data services

### PostgreSQL

- [ ] In each selected Nextcloud and Forgejo project, start its own `db` service. Verify the existing database and application role or create them for a fresh deployment. Check database ownership and the application-role connection. Keep port 5432 unpublished. [PostgreSQL guide](services/postgresql.md)
- [ ] For Immich, use the PostgreSQL image and extensions from the selected Immich release and verify that its database is healthy. [Immich guide](services/immich/README.md)

### Redis and Valkey

- [ ] For Nextcloud, verify Redis is healthy on the private backend network and confirm transactional file locking after Nextcloud startup. [Redis guide](services/redis.md)
- [ ] For Immich, start and verify the release's Valkey service on the Immich project network. [Immich guide](services/immich/README.md)

### Nextcloud

Operator input — `<administrator name and test account; devices and data to migrate, if any>`.

- [ ] Verify the `cloud` mount and its write permissions, PostgreSQL, Redis and the Traefik HTTPS route. Configure the local project and start it with data at `/var/www/nextcloud-data`. [Nextcloud guide](services/nextcloud/README.md)
- [ ] Set up and verify cron. Check HTTPS, file upload and download, and the intended DAV clients. Verify a restore before moving primary files, calendars or contacts. [Client and migration guide](services/nextcloud-clients.md)

### Forgejo

Operator input — `<administrator name and disposable private repository for verification>`.

- [ ] Prepare PostgreSQL and the Forgejo data directory with the service UID/GID. Start the project, enable the route and finish the first-run form if required. [Forgejo guide](services/forgejo/README.md)
- [ ] Clone the test repository, push a commit and verify it persists. Restore the test project on an isolated host when backup commissioning is in scope. [Forgejo restore drill](services/forgejo/README.md#back-up-and-test-recovery)

### Home Assistant

Operator input — `<local test integration or device; USB radio or Bluetooth hardware if used>`.

- [ ] Prepare persistent `/config`, start the host-network project and create or verify the owner account. Verify a direct connection before enabling the Traefik route and trusted proxy. [Home Assistant guide](services/home-assistant/README.md)
- [ ] Confirm the dashboard updates and verify a safe test automation and its logbook entry.

### Syncthing

Operator input — `<devices to pair, shared folders and required sync direction>`.

- [ ] Verify the `sync` mount and service UID/GID permissions. Start Syncthing, secure its GUI and pair an approved test device. [Syncthing guide](services/syncthing/README.md)
- [ ] Confirm direct sync and verify create, rename and delete behavior on a disposable folder before sharing primary data.

### RustDesk

Operator input — `<two LAN test devices and intended client operating systems>`.

- [ ] Start `hbbs` and `hbbr` with persistent server data. Confirm their LAN ports and retrieve the server's public key. Configure and register both clients. [RustDesk guide](services/rustdesk/README.md)
- [ ] Test a direct session and relay fallback where the client supports it. Record relay verification as pending if it cannot be exercised.

### Immich

Operator input — `<pilot photo and video library, upload devices, and external libraries, if any>`.

- [ ] Use a pinned Immich release with its Compose stack. Verify the photo mount, database directory and HTTPS certificate. Start the project and confirm the server, PostgreSQL, Valkey and machine-learning containers. [Immich guide](services/immich/README.md)
- [ ] Verify photo upload and video playback through `photos.local`, then restore the pilot library into a separate instance before migrating primary photos. [Immich pilot checks](services/immich/README.md#verify-and-protect-the-library)

### Jellyfin

Operator input — `<media libraries, playback devices and a representative video or subtitle sample>`.

- [ ] Verify the read-only media mount and writable configuration and cache. Start Jellyfin, enable the route and add the selected libraries. [Jellyfin guide](services/jellyfin/README.md)
- [ ] Verify scanning, playback, subtitles and resume on an intended client. Record whether representative media uses direct play or transcoding.

### Homepage

Operator input if selected — `<services or links to show on the dashboard>`.

- [ ] Configure only deployed service entries, start the project and enable the route. Open `home.local` and test each link. [Homepage guide](services/homepage/README.md)

## Monitoring and recovery

### Uptime Kuma

- [ ] Start Kuma on Infra with persistent storage. Add the selected service monitors and test the chosen notification channel. [Uptime Kuma guide](services/uptime-kuma/README.md)
- [ ] Verify healthy checks for deployed services. Add the backup Push monitor once the real backup job can signal success, then verify both heartbeat and missed-run alerts. [Monitor setup](services/uptime-kuma/README.md#initial-monitors)

### Backups and recovery

Operator input if selected — `<backup schedule if different from the proposed night window; irreplaceable files to include; isolated restore target>`.

- [ ] Complete the [backup inventory](backup/inventory.example.yaml). Verify the USB or SFTP repository, actual application paths, capacity and independently available recovery credentials. Run a small backup and compare a restored file's checksum. [Backup deployment guide](backup/deployment.md)
- [ ] Back up the selected application sets and verify their snapshot IDs and post-backup health. Restore at least one selected application in isolation and record other restore checks as pending until they pass. [Backup and recovery plan](backup/README.md)
- [ ] After the manual checks pass, enable the nightly timer, verify Kuma alerts and test recovery from the offline copy. Record the first scheduled run and offsite rotation when observed. [Backup acceptance checks](backup/deployment.md#4-commission-and-hand-over)
