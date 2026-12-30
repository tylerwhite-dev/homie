# Home Assistant Container

## Download and start

Use the official `ghcr.io/home-assistant/home-assistant:stable` image. Use host networking for LAN discovery and keep configuration and the recorder database on NVMe. Set `APPDATA` and `TZ` in the [OMV Compose project](openmediavault-compose.md).

```yaml
services:
  homeassistant:
    image: ghcr.io/home-assistant/home-assistant:stable
    network_mode: host
    restart: unless-stopped
    stop_grace_period: 60s
    environment:
      TZ: "${TZ:?set the time zone}"
    volumes:
      - "${APPDATA:?set the NVMe appdata path}/homeassistant:/config"
    labels:
      docker-mdns.enable: "true"
      docker-mdns.host: "ha.local"
```

Start the project and create the owner account at `http://homelab.local:8123/`. Start with LAN integrations. For a USB radio, Bluetooth or other hardware, follow the integration's setup instructions and test its permissions. With Home Assistant Container, manage integrations and companion services separately from the Home Assistant OS app manager.

## Add the Traefik route

In the [Traefik](traefik.md) project's `dynamic/ha.yaml`, add:

```yaml
http:
  routers:
    ha:
      entryPoints: [web]
      rule: Host(`ha.local`)
      service: ha
  services:
    ha:
      loadBalancer:
        servers:
          - url: http://homelab-host:8123
```

In Home Assistant 2026.8 and later, open **Settings → System → Network → HTTP server**, enable **Trust X-Forwarded-For**, and add the exact Traefik address on the `proxy` network to **Trusted proxies**. Check the source IP reported in Home Assistant if the first proxied request is rejected. Revalidate this setting when Traefik is recreated.

## Verify

Sign in at `http://ha.local/`, open a live dashboard, and add one supported LAN device. Create a test automation that can run safely. Trigger it, check what changed and look for the matching logbook entry. In the mobile Companion app, verify the local URL and device discovery or sensor sync using the actual phone.

[Container installation](https://www.home-assistant.io/installation/linux#install-home-assistant-container) · [HTTP and reverse proxy configuration](https://www.home-assistant.io/integrations/http/)
