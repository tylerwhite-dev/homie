# Homepage dashboard

## Download and start

For the optional dashboard, use [Homepage's official container](https://gethomepage.dev/installation/docker/). In [OMV Compose](openmediavault-compose.md), set `APPDATA` to the real NVMe path and create the `homepage` configuration directory. Keep the dashboard limited to the home LAN.

```yaml
services:
  homepage:
    image: ghcr.io/gethomepage/homepage:latest
    restart: unless-stopped
    environment:
      HOMEPAGE_ALLOWED_HOSTS: home.local
    volumes:
      - "${APPDATA:?set the NVMe appdata path}/homepage:/app/config"
    networks: [proxy]
    labels:
      docker-mdns.enable: "true"
      docker-mdns.host: "home.local"
      traefik.enable: "true"
      traefik.docker.network: "proxy"
      traefik.http.routers.homepage.rule: "Host(`home.local`)"
      traefik.http.services.homepage.loadbalancer.server.port: "3000"
networks:
  proxy:
    external: true
```

Start the project. In the Homepage config directory, add static links to the services you run in `services.yaml`.

```yaml
- Homelab:
    - Nextcloud:
        href: https://cloud.local/
    - Forgejo:
        href: http://git.local/
- Infra:
    - Pi-hole:
        href: http://infra.local/admin/
```

## Verify

Open `http://home.local/` from a LAN browser and click each configured link. If the dashboard reports an invalid host, compare the URL and received Host header with `HOMEPAGE_ALLOWED_HOSTS`.

[Homepage services configuration](https://gethomepage.dev/configs/services/)
