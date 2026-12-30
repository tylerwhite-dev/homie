# Immich

Run Immich on Homelab for the photo and video library. Keep files, calendars and contacts in [Nextcloud](../nextcloud/README.md). Use a dedicated upload directory on the USB SSD and keep Immich's own PostgreSQL database on NVMe.

## Download and configure

1. Choose a stable [Immich release](https://github.com/immich-app/immich/releases), download its `docker-compose.yml` and `example.env` assets, and record the release. Save the files in the Immich project directory as `compose.yaml` and `.env`. Copy [compose.override.yaml](compose.override.yaml) into the same directory. Manage this project through the [Compose CLI](../docker.md#run-a-project).
2. After [checking the mount](../storage.md#starting-storage-dependent-projects), create a dedicated `photos/immich` directory on the SSD. In the local `.env`, set `UPLOAD_LOCATION` to that absolute path, `DB_DATA_LOCATION` to a directory on NVMe, and `IMMICH_VERSION` to the exact release tag. Generate a distinct alphanumeric `DB_PASSWORD`. Keep the release's database and cache images, which are part of the upstream stack. Restrict access to `.env`.
3. Issue a certificate for `photos.local` with the same CA used for [cloud.local](../nextcloud-https.md). Use that guide's certificate procedure with `photos.local` in place of `cloud.local` and save a separate `dynamic/photos-tls.yaml` with the matching filenames. Enable the [Immich route](../traefik/README.md#enable-routes). Use the domain root for the web and mobile applications.

## Start

From the project directory on Homelab, check the exact SSD mount and verify the combined Compose configuration. The server should use the expected path at `/data`, join both networks, have restart disabled and have no published host port. Keep the upstream default network for the database, cache and machine-learning service.

```sh
sudo docker compose config --quiet
sudo docker compose pull
sudo docker compose up -d
sudo docker compose ps
```

Open `https://photos.local/` from the home LAN and create the administrator. Use a regular account for phone uploads. Repeat the mount check before starting the project after a reboot.

## Verify and protect the library

1. Upload a test photo and a representative large video through the browser. Confirm playback and check that Immich writes to the expected SSD.
2. Install the [official mobile app](https://immich.app/) on Android and iOS, then enter `https://photos.local`. Verify certificate trust on both phones. Check camera upload with the app open, in the background and after rejoining home Wi-Fi.
3. Import a small Google Photos export and compare dates, duplicates and playback. Once the pilot works, choose one camera uploader for each phone.
4. Save the Compose files, protected environment file, uploaded assets and a current database dump in the backup set. Immich's built-in database backup covers the database only. Restore a sample library into an isolated test instance before making Immich the primary library.

[Compose installation](https://docs.immich.app/install/docker-compose/) · [Reverse proxy](https://docs.immich.app/administration/reverse-proxy/) · [Mobile backup](https://docs.immich.app/features/mobile-backup/) · [Backup and restore](https://docs.immich.app/administration/backup-and-restore/)
