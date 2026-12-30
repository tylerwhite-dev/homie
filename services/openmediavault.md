# OpenMediaVault

## Download and install

Use a supported minimal [Debian installation](debian.md). On Debian 13, follow the [OMV 8 installation guide](https://docs.openmediavault.org/en/stable/installation/on_debian.html). Work through network preparation and initial configuration as part of the install. Have local console access while applying network changes. If OMV is already present, identify its release with `dpkg-query -W openmediavault` and use the matching guide.

## Start and configure

1. Open `http://HOMELAB_IP/`, sign in using the initial credentials documented for that release, and change the administrator password.
2. In OMV's network settings, verify Ethernet remains configured with DHCP and the hostname is `homelab`. Check [SSH](ssh.md) before closing the console.
3. In **System → Workbench**, set the web administration port to `8080` and apply. Reopen `http://HOMELAB_IP:8080/` before deploying [Traefik](traefik/README.md).
4. Continue with [OMV-Extras](omv-extras.md), [Docker Compose](openmediavault-compose.md), and [storage](storage.md).

## Verify

From a LAN browser, sign in at port 8080. On Homelab run `sudo ss -ltnp '( sport = :80 or sport = :8080 )'` before starting Traefik. OMV should listen on 8080 and port 80 should be available. If you lose access, run `sudo omv-firstaid` from the console to recover the network or Workbench settings.
