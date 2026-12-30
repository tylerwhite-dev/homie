# Traefik

Traefik reads routes from YAML and reaches container services through unique aliases on the shared Docker network. [docker-mdns](../docker-mdns/README.md) handles LAN name publication separately.

## Prepare the proxy network

Move [OMV](../openmediavault.md) to port 8080. Choose a Docker subnet that does not overlap your LAN, VPN or other Docker networks. This example leaves `172.30.50.10` outside the range for automatically assigned addresses.

```sh
sudo docker network create --subnet 172.30.50.0/24 --ip-range 172.30.50.128/25 proxy
```

Record the subnet and reserved Traefik address. On an existing installation, inspect the network first. If you need to change its subnet or address range, schedule a maintenance window, stop and remove the affected Compose containers while retaining their data and volumes, then recreate the shared network and start the projects again.

## Download and start

1. Copy [compose.yaml](compose.yaml) and [example.env](example.env) to the project folder. Use a local `.env` with `TRAEFIK_IP` set to the reserved address. Begin with the official v3 image, then record the tested version in `TRAEFIK_TAG`.
2. Create `dynamic/` and `certs/` in that folder. Copy [nas.yaml](dynamic/nas.yaml) into `dynamic/`.
3. Check and start with [OMV Compose](../openmediavault-compose.md). Use [LAN HTTPS](../nextcloud-https.md) to provision certificates before enabling HTTPS routes.

## Enable routes

Copy only the route files for services you run into the Traefik project's `dynamic/` directory. Add each file after its service is configured, then verify the route from the LAN.

| Route file | LAN endpoint |
|---|---|
| [nas.yaml](dynamic/nas.yaml) | `http://nas.local/` |
| [forgejo.yaml](dynamic/forgejo.yaml) | `http://git.local/` |
| [nextcloud.yaml](dynamic/nextcloud.yaml) | `https://cloud.local/` |
| [syncthing.yaml](dynamic/syncthing.yaml) | `http://sync.local/` |
| [home-assistant.yaml](dynamic/home-assistant.yaml) | `http://ha.local/` |
| [homepage.yaml](dynamic/homepage.yaml) | `http://home.local/` |
| [immich.yaml](dynamic/immich.yaml) | `https://photos.local/` |
| [jellyfin.yaml](dynamic/jellyfin.yaml) | `http://media.local/` |

Keep routes limited to the home LAN. When using the OMV editor, copy the Compose YAML and environment values into its project and keep both mounted directories relative to that project. If an earlier deployment uses Docker labels for Traefik, add the documented network aliases, remove the old Traefik labels, and deploy these file routes during the same maintenance window. Keep the docker-mdns labels.

## Verify

From a LAN client, substitute the actual IP for `HOMELAB_IP`.

```sh
curl -I --resolve nas.local:80:HOMELAB_IP http://nas.local/
curl -I http://nas.local/
```

Expect the OMV page or its login redirect. The first request tests routing with a known IP. The second also tests mDNS. For a 502, check the backend listener and either the container alias on `proxy` or the host endpoint. For HTTPS, use the public CA certificate and the intended hostname to verify name matching and trust.

Recreate a test backend and verify that the same URL still works. Recreate Traefik and confirm that it keeps the reserved address before testing services that trust it as a proxy.

[File provider](https://doc.traefik.io/traefik/reference/routing-configuration/other-providers/file/) · [Docker network aliases](https://docs.docker.com/reference/compose-file/services/#aliases)
