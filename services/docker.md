# Docker Engine and Docker Compose

## Download and start

- On Homelab, install Docker through [openmediavault-compose](openmediavault-compose.md), using the OMV-Extras Docker repository.
- On Infra, use [Docker Engine for Debian](https://docs.docker.com/engine/install/debian/) on supported Debian or the supported 64-bit Raspberry Pi OS path described there. For Raspberry Pi OS (32-bit), check [Docker's Raspberry Pi OS guide](https://docs.docker.com/engine/install/raspberry-pi-os/) and [Uptime Kuma's](uptime-kuma/README.md) image platform before installation. Use the codename and architecture reported by Infra. Install Docker Engine and the Compose plugin from the same package source.

```sh
sudo systemctl enable --now docker
sudo docker version
sudo docker compose version
sudo docker run --rm hello-world
```

## Run a project

On Homelab, import projects into OMV using the [Compose guide](openmediavault-compose.md). For a CLI-managed project on Infra, run these from its project directory. Keep a project under one management workflow.

```sh
sudo docker compose config --quiet
sudo docker compose pull
sudo docker compose up -d
sudo docker compose ps
sudo docker compose logs --tail=80
```

Before using the services regularly, record the image tags that passed your checks. Store environment files containing credentials on the device with restricted permissions and keep them out of Git. Check the ports Docker publishes against the [Docker firewall documentation](https://docs.docker.com/engine/network/packet-filtering-firewalls/). Keep the services on the LAN and test the published ports from a network where clients will use them.
