# Home Assistant Container

## Download and start

Use the official `ghcr.io/home-assistant/home-assistant:stable` image. Use host networking for LAN discovery and keep configuration and the recorder database on NVMe. Set `APPDATA` and `TZ` in the [OMV Compose project](../openmediavault-compose.md).

Copy [compose.yaml](compose.yaml) and [example.env](example.env) into the OMV Compose project directory. Save the filled template as the project's local `.env`.

Start the project and create the owner account at `http://homelab.local:8123/`. Start with LAN integrations. For a USB radio, Bluetooth or other hardware, follow the integration's setup instructions and test its permissions. With Home Assistant Container, manage integrations and companion services separately from the Home Assistant OS app manager.

## Add the Traefik route

Enable the Home Assistant route using [the Traefik guide](../traefik/README.md#enable-routes).

In Home Assistant 2026.8 and later, open **Settings → System → Network → HTTP server**, enable **Trust X-Forwarded-For**, and add the exact Traefik address on the `proxy` network to **Trusted proxies**. Check the source IP reported in Home Assistant if the first proxied request is rejected. Check the setting after recreating Traefik. Its address should match the [reserved proxy address](../traefik/README.md#prepare-the-proxy-network).

## Verify

Sign in at `http://ha.local/`, open a live dashboard, and add one supported LAN device. Create a test automation that can run safely. Trigger it, check what changed and look for the matching logbook entry. In the mobile Companion app, verify the local URL and device discovery or sensor sync using the actual phone.

[Container installation](https://www.home-assistant.io/installation/linux#install-home-assistant-container) · [HTTP and reverse proxy configuration](https://www.home-assistant.io/integrations/http/)
