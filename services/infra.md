# Infra setup

## Download and start

1. Download [Raspberry Pi Imager](https://www.raspberrypi.com/software/) and select the target device, then Raspberry Pi OS Lite (64-bit). Write it to the intended boot media.
2. In Imager's customisation settings, set hostname `infra`, create an administrator, and enable SSH with the administrator's public key. Connect Infra to the main home network over Ethernet and boot.
3. Find Infra in the router's device list and [reserve its Ethernet IP](router.md). Reconnect or reboot Infra, then check the address.
4. Sign in via [SSH](ssh.md), apply OS updates with `sudo apt update && sudo apt full-upgrade`, then configure [Avahi](avahi.md) and [Pi-hole](pi-hole.md). Add [Docker](docker.md) and [Uptime Kuma](uptime-kuma/README.md) after testing DNS.

## Verify

Run `hostname -s`, `dpkg --print-architecture`, `ip -br address` and `ip route`. Check for hostname `infra`, architecture `arm64` and the reserved IPv4 address on Ethernet. The default route should go through the home router. Test `ssh USER@infra.local` from a second device. Check `free -h` and `df -h` after starting both services, then check `docker stats --no-stream` for the Kuma workload.

[Headless setup](https://www.raspberrypi.com/documentation/computers/getting-started.html)
