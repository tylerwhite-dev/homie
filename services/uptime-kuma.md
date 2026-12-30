# Uptime Kuma on Infra

## Download and start

Install [Docker](docker.md) on [Infra](infra.md) and create `/srv/compose/uptime-kuma/compose.yaml`. Keep Kuma's database on Infra's local storage. The container shares the host's network stack. Check name resolution from inside the container.

```yaml
services:
  kuma:
    image: louislam/uptime-kuma:2
    restart: unless-stopped
    network_mode: host
    environment:
      UPTIME_KUMA_HOST: "${INFRA_IP:?set the reserved Ethernet IP}"
    volumes:
      - kuma-data:/app/data
volumes:
  kuma-data:
```

Set `INFRA_IP` in the project environment, validate and start using the [CLI workflow](docker.md#run-a-project). Open `http://infra.local:3001/` and create the administrator account.

## Verify

1. Add a TCP monitor on `homelab.local:22` and an HTTP monitor on `http://nas.local/`. Check that both monitors report that the services are up. To diagnose mDNS from Kuma's runtime, run `sudo docker compose exec kuma node -e "require('node:dns').lookup('nas.local', console.log)"`. A good result is Homelab's current LAN IP.
2. If the container can't resolve mDNS names, test with a monitor pointed at Homelab's current IP. Update that monitor if DHCP gives Homelab a new address. For an HTTP monitor against the IP, add the service hostname in the monitor's `Host` header so Traefik selects the intended route.
3. Add HTTP and TCP monitors for deployed services. A deliberate Homelab service stop during commissioning should mark its monitor down while Kuma and Pi-hole remain reachable on Infra. Verify recovery after restarting the service.
4. Keep the initial set of monitors small on Infra and review memory, disk usage and monitor history after Kuma has collected some history.

To monitor Nextcloud over HTTPS, copy the public CA certificate from [the LAN HTTPS setup](nextcloud-https.md) to Infra. Bind it into Kuma read-only and set `NODE_EXTRA_CA_CERTS` to that in-container filename. Recreate Kuma and verify an HTTPS monitor for `https://cloud.local/status.php` with certificate verification enabled.

[Upstream installation](https://github.com/louislam/uptime-kuma/wiki/How-to-Install) · [Environment variables](https://github.com/louislam/uptime-kuma/wiki/Environment-Variables)
