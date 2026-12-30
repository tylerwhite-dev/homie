# Avahi and mDNS

## Install and start

Run `hostname -s` on both nodes. Use `homelab` on the OMV host and `infra` on the other node. Set Homelab's name in OMV. If Avahi is missing, install it from the system repositories.

```sh
sudo apt update
sudo apt install avahi-daemon avahi-utils
sudo systemctl enable --now avahi-daemon
```

Keep the clients and servers on the same multicast-capable LAN for initial testing. Allow UDP 5353 on that LAN. Avahi publishes the node names. [docker-mdns](docker-mdns/README.md) registers the Homelab application names with Avahi.

## Verify

```sh
systemctl is-active avahi-daemon
avahi-resolve-host-name -4 homelab.local
avahi-resolve-host-name -4 infra.local
```

Run the resolution checks from another Linux LAN device with `avahi-utils`. Confirm each result matches the host's Ethernet IP. On each client OS, open a service by hostname or use the name to connect over SSH. If the IP works and the name fails, check whether the client supports mDNS, whether Wi-Fi isolates clients and whether multicast crosses the segments between the client and host.

[Debian Avahi daemon manual](https://manpages.debian.org/trixie/avahi-daemon/avahi-daemon.8.en.html)
