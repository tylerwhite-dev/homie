# Forgejo LTS

## Download and configure

Use [Forgejo 15 LTS](https://forgejo.org/releases/15.x/) with its own [PostgreSQL](postgresql.md) service. Create a project in [OMV Compose](openmediavault-compose.md) and set `APPDATA` to the NVMe appdata path. Set `FORGEJO_UID` and `FORGEJO_GID` to the service account's user and group IDs. Set distinct `POSTGRES_ADMIN_PASSWORD` and `FORGEJO_DB_PASSWORD` values locally. Create the Forgejo data directory and give that user and group ownership.

```yaml
services:
  forgejo:
    image: codeberg.org/forgejo/forgejo:15
    restart: unless-stopped
    depends_on:
      db:
        condition: service_healthy
    environment:
      USER_UID: "${FORGEJO_UID:?set the Forgejo user ID}"
      USER_GID: "${FORGEJO_GID:?set the Forgejo group ID}"
      FORGEJO__database__DB_TYPE: postgres
      FORGEJO__database__HOST: db:5432
      FORGEJO__database__NAME: forgejo
      FORGEJO__database__USER: forgejo
      FORGEJO__database__PASSWD: "${FORGEJO_DB_PASSWORD:?set the Forgejo database password}"
      FORGEJO__server__ROOT_URL: http://git.local/
      FORGEJO__server__DISABLE_SSH: "true"
      FORGEJO__service__DISABLE_REGISTRATION: "true"
    volumes:
      - "${APPDATA:?set the NVMe appdata path}/forgejo:/data"
    networks: [proxy, forgejo_backend]
    labels:
      docker-mdns.enable: "true"
      docker-mdns.host: "git.local"
      traefik.enable: "true"
      traefik.docker.network: "proxy"
      traefik.http.routers.forgejo.rule: "Host(`git.local`)"
      traefik.http.services.forgejo.loadbalancer.server.port: "3000"
  db:
    image: postgres:17
    restart: unless-stopped
    environment:
      POSTGRES_PASSWORD: "${POSTGRES_ADMIN_PASSWORD:?set the PostgreSQL bootstrap password}"
    volumes:
      - "${APPDATA:?set the NVMe appdata path}/postgres/forgejo:/var/lib/postgresql/data"
    networks: [forgejo_backend]
    healthcheck:
      test: ["CMD", "pg_isready", "-h", "127.0.0.1", "-U", "postgres"]
      interval: 10s
      timeout: 5s
      retries: 10
networks:
  proxy:
    external: true
  forgejo_backend:
    name: forgejo_backend
    internal: true
```

## Start and verify

1. Check the project and create its database using the [PostgreSQL guide](postgresql.md#download-and-start). Start the full project in OMV.
2. Open `http://git.local/`. In the installation form confirm PostgreSQL and the server URL, and expand **Administrator Account Settings** to create the first administrator.
3. Create a private test repository. From a Git client on the LAN, clone the URL shown in Forgejo, add a commit, and push it. Confirm the commit appears in the browser and the repository persists across a restart.
4. The example uses Git over HTTP for the first LAN tests. The host keeps SSH on `homelab.local:22`. If you want Git over SSH, publish Forgejo's SSH server on a separate LAN port and check the clone URL Forgejo displays.

[Forgejo Docker installation](https://forgejo.org/docs/v15.0/admin/installation/docker/)
