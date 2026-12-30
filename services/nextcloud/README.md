# Nextcloud

## Download and configure

Use the official `nextcloud:35-apache` image with [PostgreSQL](../postgresql.md) and [Redis](../redis.md). First configure [LAN HTTPS for cloud.local](../nextcloud-https.md) on Traefik. Use the [client and migration guide](../nextcloud-clients.md) to set up file sync, calendars, contacts and photo uploads on each device.

Create a project in [OMV Compose](../openmediavault-compose.md). In its local environment, set `APPDATA` to the NVMe appdata path, `STORAGE_ROOT` to the verified [SSD mount](../storage.md), and `NEXTCLOUD_DB_PASSWORD` and `POSTGRES_ADMIN_PASSWORD` to distinct local passwords. Set `TRAEFIK_IP` to the [address reserved for Traefik](../traefik/README.md#prepare-the-proxy-network) on the shared Docker network.

Copy [compose.yaml](compose.yaml) and [example.env](example.env) into the OMV Compose project directory. Save the filled environment template as a protected local `.env`.

## Start

1. Check the Compose project and create its database using the [PostgreSQL guide](../postgresql.md#download-and-start) from the actual OMV project directory. Check the [storage mount](../storage.md#starting-storage-dependent-projects) before starting Nextcloud. Give the image's `www-data` user write access to the empty `cloud` directory. Change ownership on that directory only.
2. Start the project in OMV and open `https://cloud.local/`. In the first-run form create an administrator. Under **Storage & database**, set the data folder to `/var/www/nextcloud-data`. If asked for database settings, select PostgreSQL and use database and user `nextcloud`, the application-role password, and host `db`.
3. In Nextcloud administration select **Cron** under background jobs. Schedule `docker compose exec -T --user www-data app php -f /var/www/html/cron.php` every five minutes from the OMV project directory, under an account that can access Docker. Run the command once by hand, then check the last run time in Nextcloud's admin interface.

## Verify

Open `https://cloud.local/status.php` and confirm `installed` is true. Run `sudo docker compose exec --user www-data app php occ config:system:get datadirectory` and expect `/var/www/nextcloud-data`. Check the underlying mount on Homelab. Upload, download and delete a disposable file using a test account, and verify [Redis locking](../redis.md#verify). Then run the [client tests](../nextcloud-clients.md#verify-before-migration).

[Official Nextcloud image](https://hub.docker.com/_/nextcloud/) · [System requirements](https://docs.nextcloud.com/server/stable/admin_manual/installation/system_requirements.html)
