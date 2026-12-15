# **RustDesk — remote access**

RustDesk Server OSS runs on Homelab using Docker Compose with host networking. `hbbs` registers devices and coordinates direct connections; `hbbr` provides a fallback relay when P2P is unavailable. Successful P2P connections on the local network do not use the relay.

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

### **Docker Compose**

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

Start from `/srv/compose/rustdesk/` with `docker compose up -d`. Read the public key with `cat /srv/appdata/rustdesk/id_ed25519.pub`. The private key is not shared with clients. The host firewall restricts access to the ports to the local network.

### **Clients**

Install RustDesk on both controlling and controlled devices. Under `Settings → Network → ID/Relay Server`, enter `homelab.local` and the server's public key; leave API Server empty. Connect using the remote device's ID and password or user confirmation.

For unattended access, prefer the native DEB package with a system service on Linux and the installed client on Windows. Flatpak is suitable for outgoing connections. Homelab remains headless; if desktop access is needed, XFCE/X11 and the native RustDesk client can be installed. Headless operation may require a virtual display or an HDMI dummy plug. SSH and OMV remain the primary server management tools.

Documentation: https://rustdesk.com/docs/en/self-host/rustdesk-server-oss/docker/

