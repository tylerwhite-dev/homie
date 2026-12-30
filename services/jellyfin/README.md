# Jellyfin

Run Jellyfin on Homelab for movies, TV and music. Keep the server configuration and cache on NVMe and mount the media library read-only from the USB SSD.

## Download and start

1. Choose a supported release of the [official image](https://jellyfin.org/docs/general/installation/container/). Copy [compose.yaml](compose.yaml) and [example.env](example.env) to the [OMV Compose](../openmediavault-compose.md) project folder. Use a local `.env` and set `JELLYFIN_TAG`, `APPDATA` and `STORAGE_ROOT`.
2. [Verify the external mount](../storage.md#starting-storage-dependent-projects) and create the relevant `media/movies`, `media/tv` and `media/music` directories on it. Put a few test files there. Ensure Jellyfin can read them and write to its NVMe configuration and cache paths.
3. Check and start the project. Enable the [Jellyfin route](../traefik/README.md#enable-routes). Open `http://media.local/` on the trusted LAN, create the administrator, then add libraries using the paths under `/media`. Disable remote access in Jellyfin's networking settings during the LAN pilot.

## Verify

- Sign in with an ordinary user on the TV or another supported client using `http://media.local/`. Confirm the library scan, metadata, playback, subtitles and resume on a second device using the same profile.
- Try a high-bitrate or 4K file with your usual subtitles. Check the Jellyfin dashboard for Direct Play, Direct Stream or Transcoding. Configure [hardware acceleration](https://jellyfin.org/docs/general/administration/hardware-acceleration/) if the test shows a need for video transcoding.
- Before starting after a reboot, check the SSD mount again. If media goes missing, check the mount before starting another library scan.
- Keep the Compose settings and Jellyfin configuration in the backup set. Protect media you cannot replace separately. Store client URLs with the deployment notes so you can reconnect clients after a restore.

[Library setup](https://jellyfin.org/docs/general/server/libraries/) · [Clients](https://jellyfin.org/docs/general/clients/) · [Playback compatibility](https://jellyfin.org/docs/general/clients/codec-support/)
