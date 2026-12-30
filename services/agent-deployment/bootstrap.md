# Host preparation

## Obtain access

Apply these checks only to the hosts and shared infrastructure needed for the agreed deployment.

1. If either node has no operating system, follow the [Debian](../debian.md) and [Infra](../infra.md) guides with the operator. Confirm the target boot disk before any write. The operator provides console access or completes the physical installation.
2. Use the Ethernet addresses shown by the router or the console. Confirm the SSH host key through a trusted channel and test the key and sudo access before changing SSH settings. Follow the [SSH guide](../ssh.md) for login and recovery.
3. Confirm the [DHCP reservations](../router.md) by Ethernet MAC and record both IPs in the inventory. Take note of the current DHCP and DNS settings before applying changes.

On each node, collect these facts before installing services.

```sh
hostname -s
cat /etc/os-release
dpkg --print-architecture
ip -br address
ip route
findmnt /
sudo ss -lntup
```

Match the host, architecture, root device and interface to the intended node. Keep direct access by IP while setting up local names.

## Prepare Homelab and Infra

- **Homelab** — Follow [OMV](../openmediavault.md), [OMV-Extras](../omv-extras.md), [OMV Compose](../openmediavault-compose.md) and [Docker](../docker.md). Move the OMV web interface to 8080, confirm direct LAN access, and record the real Compose and appdata locations. Confirm Docker and Compose work and ports 80 and 443 are available before starting Traefik.
- **Infra** — Configure [Avahi](../avahi.md) and, when selected, install [Pi-hole](../pi-hole.md) with the inventory's Ethernet interface and upstream resolver. Test direct DNS on port 53 from one client and confirm the query in Pi-hole before changing router DNS. Leave DHCP on the router. Install [Docker](../docker.md) when running Kuma.
- **Both nodes** — Use the [Avahi checks](../avahi.md) from a second LAN device. Confirm both node names resolve to the recorded IPs. An address or name change needs a direct-access recovery path.

## Verify the USB SSD

Use the [storage guide](../storage.md) to mount the verified filesystem in OMV and prepare directories for the selected services. The first deployment uses one USB SSD. Record its filesystem UUID and the exact mountpoint that OMV assigns.

Set `STORAGE_ROOT` to that mountpoint in the shell on Homelab.

```sh
lsblk -o NAME,TRAN,SIZE,FSTYPE,UUID,MOUNTPOINTS
findmnt --mountpoint "$STORAGE_ROOT" -o TARGET,SOURCE,FSTYPE,UUID
```

Require the exact mountpoint and expected UUID. If the mount is missing or different, stop before creating directories, changing permissions or starting the affected projects. Check it again after every reboot before starting Nextcloud, Syncthing, Immich or Jellyfin. Verify the relevant account can read or write its own directory as required by the service guide.

## Bring up the first route

Use this section when deploying Traefik or a service that uses it.

1. Start [docker-mdns](../docker-mdns/README.md) with the actual Ethernet interface. Confirm its logs show access to Docker and Avahi.
2. Use `sudo docker network ls` and `sudo docker network inspect proxy` to check the shared network. If it is absent, create it using the confirmed, non-overlapping subnet and range from the [Traefik guide](../traefik/README.md#prepare-the-proxy-network). If it already exists, confirm its IP range and the intended Traefik address before reusing it.
3. Start [Traefik](../traefik/README.md) with the NAS route. Test the OMV port by IP, then the route with `curl --resolve`, then `http://nas.local/` from a LAN client. Continue to web applications after the first route passes.
4. For Nextcloud or Immich, follow the [LAN HTTPS guide](../nextcloud-https.md) from an approved administration computer. Issue one leaf certificate for each selected name. Stage the leaf certificates, protected leaf keys and corresponding TLS files in the actual Traefik project. Keep the CA signing key on the issuing computer and copy only the public CA certificate to clients and Infra.
