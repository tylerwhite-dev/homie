# Uptime Kuma on Infra

## Download and start

Install [Docker](../docker.md) on [Infra](../infra.md). Keep Kuma's database on Infra's local storage. The container shares the host's network stack. Check name resolution from inside the container.

Copy [compose.yaml](compose.yaml) and [example.env](example.env) into `/srv/compose/uptime-kuma/`. Save the filled template as `.env` in that directory.

Set `INFRA_IP` in the project environment, validate and start using the [CLI workflow](../docker.md#run-a-project). Open `http://infra.local:3001/` or use the reserved Infra IP on port 3001. Create the administrator account.

## Initial monitors

Use the addresses from the [router's DHCP reservations](../router.md). Add the monitors as each service is deployed.

| Name | Type and target | What it checks |
|---|---|---|
| Homelab SSH | TCP port 22 on `HOMELAB_IP`, every 60 seconds | Homelab is reachable and SSH answers even if local names fail. |
| Pi-hole DNS | DNS, query type A for `example.org` using `INFRA_IP`, every 60 seconds | Pi-hole returns a DNS answer. Upstream or WAN failures can also affect this check. |
| Nextcloud HTTPS | HTTP(s) JSON Query on `https://cloud.local/status.php`, JSON query `installed = true and maintenance = false`, expected value `true`, every 60 seconds | Name resolution, TLS, routing and a basic application response. |
| Homelab backup | Push, after a backup job exists | The backup job reports only after it has successfully completed. For a daily job, start with a 30-hour interval and verify the deadline. |

For the HTTPS monitor, copy only the public CA certificate from [the LAN HTTPS setup](../nextcloud-https.md) to Infra. Bind it into Kuma read-only and set `NODE_EXTRA_CA_CERTS` to its path inside the container. Recreate Kuma with certificate verification enabled. Check resolution from the container if the HTTPS monitor fails.

```sh
sudo docker compose exec kuma node -e "require('node:dns').lookup('cloud.local', console.log)"
```

Use a short test interval when commissioning the backup monitor. Keep its generated Push URL in a protected local file accessible to the job. Call that URL after success, then skip a test heartbeat to verify the missed-run alert. A heartbeat reports that the job finished. Verify the backup separately by restoring from it.

## Verify and alert

1. Choose one notification channel you already use. Associate it with the monitors and test the notification from Kuma.
2. Stop only Nextcloud during a maintenance window. Its HTTPS monitor should fail while SSH and DNS remain up. Restart it and verify recovery.
3. Shut down Homelab cleanly. Confirm Kuma and Pi-hole remain reachable on Infra and the Homelab monitors fail. Start Homelab and check that both recover.
4. Once Immich and Jellyfin are in use, add one HTTP monitor for each. Check Kuma's memory, disk usage and monitor history on Infra before adding more. An alert from Infra depends on its power, network and the notification channel.

[Upstream installation](https://github.com/louislam/uptime-kuma/wiki/How-to-Install) · [Environment variables](https://github.com/louislam/uptime-kuma/wiki/Environment-Variables)
