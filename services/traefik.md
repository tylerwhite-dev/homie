# Traefik

## Download and start

Move [OMV](openmediavault.md) to port 8080. On Homelab, create the shared application network once with `sudo docker network create proxy`. Record its subnet with `sudo docker network inspect proxy --format '{{range .IPAM.Config}}{{println .Subnet}}{{end}}'`. Use the official `traefik:v3` image and [OMV Compose](openmediavault-compose.md).

```yaml
services:
  traefik:
    image: traefik:v3
    restart: unless-stopped
    ports:
      - "80:80"
    command:
      - --entrypoints.web.address=:80
      - --providers.docker=true
      - --providers.docker.exposedbydefault=false
      - --providers.docker.network=proxy
      - --providers.file.directory=/etc/traefik/dynamic
    extra_hosts:
      - "homelab-host:host-gateway"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
      - ./dynamic:/etc/traefik/dynamic:ro
    networks: [proxy]
    labels:
      docker-mdns.enable: "true"
      docker-mdns.host: "nas.local"
networks:
  proxy:
    external: true
```

Create `dynamic/nas.yaml` in the project folder before starting Traefik.

```yaml
http:
  routers:
    nas:
      entryPoints: [web]
      rule: Host(`nas.local`)
      service: nas
  services:
    nas:
      loadBalancer:
        servers:
          - url: http://homelab-host:8080
```

Application guides provide Docker labels or an additional file route for individual services. Limit control of Traefik to administrators. Its Docker socket mount grants access to the Docker API. Keep the HTTP entrypoint on the trusted LAN. Check browser and native client compatibility before depending on plaintext HTTP.

## Verify

From a LAN client, substitute the actual IP for `HOMELAB_IP`.

```sh
curl -I --resolve nas.local:80:HOMELAB_IP http://nas.local/
curl -I http://nas.local/
```

Expect the OMV page or its login redirect. The first request gives curl the IP directly so you can test the Traefik route and OMV before testing mDNS. If Traefik returns 502, check that the host's 8080 listener is reachable from the Docker bridge. Repeat the test for each new service hostname.

[Docker provider](https://doc.traefik.io/traefik/reference/install-configuration/providers/docker/) · [File provider](https://doc.traefik.io/traefik/reference/install-configuration/providers/file/)
