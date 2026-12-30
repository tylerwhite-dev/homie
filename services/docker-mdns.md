# docker-mdns

## Download and start

Use [Avahi](avahi.md) on Homelab and [Docker](docker.md). Use the [phyber/docker-mdns](https://github.com/phyber/docker-mdns) image. Use `amd64-latest` on amd64 or `aarch64-latest` on arm64. Set `LAN_INTERFACE` to the Ethernet interface found with `ip -br address`.

```yaml
services:
  mdns:
    image: ghcr.io/phyber/docker-mdns:${MDNS_TAG:?set the image tag}
    network_mode: host
    command: ["${LAN_INTERFACE:?set the Ethernet interface}"]
    restart: unless-stopped
    volumes:
      - /run/dbus/system_bus_socket:/var/run/dbus/system_bus_socket:rw
      - /var/run/docker.sock:/var/run/docker.sock:ro
```

Start using [OMV Compose](openmediavault-compose.md). The publisher needs access to the Docker API and Avahi's system D-Bus. Treat those mounts as privileged access and keep the project under administrator control.

## Verify

1. Start [Traefik](traefik.md) with its `nas.local` label and check the publisher's logs. From another LAN device run `avahi-resolve-host-name -4 nas.local` and compare the result with Homelab's Ethernet IP.
2. Open `http://nas.local/` and confirm OMV loads. If the name resolves but HTTP fails, check the [Traefik route](traefik.md).
3. With local console access and time for a brief outage, give Homelab a DHCP lease with a different IP address. Confirm its node and application names resolve to the new IP on a second device. Record the observed update time and whether the publisher or client needed recovery. This test is still pending. Record whether the aliases update on their own.
