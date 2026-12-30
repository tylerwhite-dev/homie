# Debian on Homelab

## Download and install

On Homelab, use Debian 13 (Trixie) amd64 with OMV 8. If the host already runs OMV, record its version and use the documentation for that release.

1. Download the matching [Debian netinst image and checksums](https://www.debian.org/releases/stable/debian-installer/). Verify the image against the published checksum and write it to a spare USB stick.
2. Boot from the stick. Identify the target NVMe by model and capacity before partitioning. Keep external storage disconnected during installation and use Ethernet with DHCP.
3. Set the hostname to `homelab`. Select SSH server and standard system utilities, leaving desktop environments unchecked.
4. Reboot from the NVMe and check the local console before installing [OpenMediaVault](openmediavault.md).

## Verify

```sh
cat /etc/os-release
dpkg --print-architecture
hostname -s
ip -br address
ip route
findmnt /
```

Check that the host runs Debian 13, calls itself `homelab`, mounts its root filesystem from NVMe and has a LAN address. Use the IP for [SSH](ssh.md) until [Avahi](avahi.md) is available.
