# RustDesk remote access

RustDesk Server OSS runs on Homelab using Docker Compose with host networking. `hbbs` registers devices and helps clients connect directly. When a direct connection fails, clients can fall back to `hbbr`. A direct LAN session sends traffic between the two clients.

```mermaid
flowchart TD
    subgraph Server["<b>homelab.local</b>"]
        hbbs["hbbs · ID / rendezvous"]
        hbbr["hbbr · relay"]
    end
    hbbs --- ClientA[Client A]
    hbbs --- ClientB[Client B]
    ClientA <-->|Direct P2P| ClientB
    ClientA -.->|Fallback| hbbr
    ClientB -.->|Fallback| hbbr
```

| Parameter | Choice |
|---|---|
| ID Server | `homelab.local` |
| Relay Server | Automatic or `homelab.local:21117` |
| Ports | TCP 21115–21117, UDP 21116 |
| Reverse Proxy | Not required |
| Access | LAN only, with no ports forwarded to the internet |
| Compose | `/srv/compose/rustdesk/compose.yaml` |
| Data | `/srv/appdata/rustdesk/` |

## Docker Compose

```yaml
services:
  hbbs:
    image: rustdesk/rustdesk-server:latest
    command: hbbs
    network_mode: host
    volumes:
      - /srv/appdata/rustdesk:/root
    depends_on:
      - hbbr
    restart: unless-stopped

  hbbr:
    image: rustdesk/rustdesk-server:latest
    command: hbbr
    network_mode: host
    volumes:
      - /srv/appdata/rustdesk:/root
    restart: unless-stopped
```

Start from `/srv/compose/rustdesk/` with `docker compose up -d`. Read the public key with `cat /srv/appdata/rustdesk/id_ed25519.pub`. Keep the private key on Homelab. Use the host firewall to limit access to the RustDesk ports to the LAN.

## Clients

Install RustDesk on both devices. Under `Settings → Network → ID/Relay Server`, enter `homelab.local` and the server's public key. Leave API Server empty. Connect using the remote device's ID and password or user confirmation.

For unattended access, prefer the native DEB package with a system service on Linux and the installed client on Windows. Flatpak is suitable for outgoing connections. For desktop access to the headless Homelab host, install XFCE/X11 and the native RustDesk client. Headless operation may require a virtual display or an HDMI dummy plug. SSH and OMV remain the primary server management tools.

## Verify

1. Download clients for your devices from the [RustDesk releases](https://github.com/rustdesk/rustdesk/releases). Create or import the server project with [OMV Compose](openmediavault-compose.md). Confirm both containers are running and their logs show successful startup. On Homelab, check TCP ports 21115–21117 and UDP 21116 with `sudo ss -lntup`.
2. Register two clients on the main home network with the server name and public key. Connect by device ID and check the session information for a direct connection. Confirm input and screen sharing work with the controlled device's OS permissions.
3. If the chosen client offers an **Always connect via relay** option, enable it for a test and set the relay address to `homelab.local:21117`. Reconnect and confirm the session reports a relay connection. Restore the original client setting. If the option is unavailable, record relay verification as pending.
4. Repeat on each client OS and after a DHCP address change. If a client can't resolve `homelab.local`, try Homelab's current IP. If the IP works, check name resolution. If it also fails, check the server and firewall.

[RustDesk Server OSS documentation](https://rustdesk.com/docs/en/self-host/rustdesk-server-oss/docker/)

