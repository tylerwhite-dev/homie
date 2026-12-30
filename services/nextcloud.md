# Nextcloud

## Download and configure

Use the official `nextcloud:35-apache` image with [PostgreSQL](postgresql.md) and [Redis](redis.md). First configure [LAN HTTPS for cloud.local](nextcloud-https.md) on Traefik. Use the [client and migration guide](nextcloud-clients.md) to set up file sync, calendars, contacts and photo uploads on each device.

Create a project in [OMV Compose](openmediavault-compose.md). In its local environment, set `APPDATA` to the NVMe appdata path, `STORAGE_ROOT` to the verified [SSD mount](storage.md), and `NEXTCLOUD_DB_PASSWORD` and `POSTGRES_ADMIN_PASSWORD` to distinct local passwords. Run `sudo docker network inspect proxy` and set `TRAEFIK_IP` to Traefik's address on the `proxy` network. If you recreate Traefik, check its address again. If it changed, update the variable and recreate the Nextcloud app container.

```yaml
services:
  app:
    image: nextcloud:35-apache
    restart: "no"
    depends_on:
      db:
        condition: service_healthy
      redis:
        condition: service_healthy
    environment:
      POSTGRES_HOST: db
      POSTGRES_DB: nextcloud
      POSTGRES_USER: nextcloud
      POSTGRES_PASSWORD: "${NEXTCLOUD_DB_PASSWORD:?set the Nextcloud database password}"
      REDIS_HOST: redis
      NEXTCLOUD_DATA_DIR: /var/www/nextcloud-data
      NEXTCLOUD_TRUSTED_DOMAINS: cloud.local
      APACHE_DISABLE_REWRITE_IP: "1"
      TRUSTED_PROXIES: "${TRAEFIK_IP:?set the Traefik proxy address}"
      OVERWRITEPROTOCOL: https
      OVERWRITECLIURL: https://cloud.local
    volumes:
      - "${APPDATA:?set the NVMe appdata path}/nextcloud:/var/www/html"
      - type: bind
        source: "${STORAGE_ROOT:?set the verified mount path}/cloud"
        target: /var/www/nextcloud-data
        bind:
          create_host_path: false
    networks: [proxy, nextcloud_backend]
    labels:
      docker-mdns.enable: "true"
      docker-mdns.host: "cloud.local"
      traefik.enable: "true"
      traefik.docker.network: "proxy"
      traefik.http.routers.nextcloud.rule: "Host(`cloud.local`)"
      traefik.http.routers.nextcloud.entrypoints: "websecure"
      traefik.http.routers.nextcloud.tls: "true"
      traefik.http.services.nextcloud.loadbalancer.server.port: "80"
  db:
    image: postgres:17
    restart: unless-stopped
    environment:
      POSTGRES_PASSWORD: "${POSTGRES_ADMIN_PASSWORD:?set the PostgreSQL bootstrap password}"
    volumes:
      - "${APPDATA:?set the NVMe appdata path}/postgres/nextcloud:/var/lib/postgresql/data"
    networks: [nextcloud_backend]
    healthcheck:
      test: ["CMD", "pg_isready", "-h", "127.0.0.1", "-U", "postgres"]
      interval: 10s
      timeout: 5s
      retries: 10
  redis:
    image: redis:8
    restart: unless-stopped
    volumes:
      - "${APPDATA:?set the NVMe appdata path}/redis:/data"
    networks: [nextcloud_backend]
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 10
networks:
  proxy:
    external: true
  nextcloud_backend:
    name: nextcloud_backend
    internal: true
```

## Start

1. Check the Compose project and create its database using the [PostgreSQL guide](postgresql.md#download-and-start) from the actual OMV project directory. Check the [storage mount](storage.md#starting-storage-dependent-projects) before starting Nextcloud. Give the image's `www-data` user write access to the empty `cloud` directory. Change ownership on that directory only.
2. Start the project in OMV and open `https://cloud.local/`. In the first-run form create an administrator. Under **Storage & database**, set the data folder to `/var/www/nextcloud-data`. If asked for database settings, select PostgreSQL and use database and user `nextcloud`, the application-role password, and host `db`.
3. In Nextcloud administration select **Cron** under background jobs. Schedule `docker compose exec -T --user www-data app php -f /var/www/html/cron.php` every five minutes from the OMV project directory, under an account that can access Docker. Run the command once by hand, then check the last run time in Nextcloud's admin interface.

## Verify

Open `https://cloud.local/status.php` and confirm `installed` is true. Run `sudo docker compose exec --user www-data app php occ config:system:get datadirectory` and expect `/var/www/nextcloud-data`. Check the underlying mount on Homelab. Upload, download and delete a disposable file using a test account, and verify [Redis locking](redis.md#verify). Then run the [client tests](nextcloud-clients.md#verify-before-migration).

[Official Nextcloud image](https://hub.docker.com/_/nextcloud/) · [System requirements](https://docs.nextcloud.com/server/stable/admin_manual/installation/system_requirements.html)
