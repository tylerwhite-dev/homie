# Pi-hole on Infra

## Download and install

Use the [reserved Infra address](router.md) and the [Raspberry Pi OS installation](infra.md). Check that TCP and UDP port 53 and the planned web port 80 are available with `sudo ss -lntup`. Install Pi-hole natively from the upstream installer.

```sh
curl -fL https://install.pi-hole.net -o basic-install.sh
less basic-install.sh
sudo bash basic-install.sh
sudo pihole setpassword
```

In the installer, select Ethernet and an upstream DNS resolver that Infra can reach. Enable the web interface. Keep Pi-hole DHCP off because the home router provides DHCP. Give clients from the home segment access to DNS. Keep `.local` resolution with [Avahi](avahi.md).

## Start and verify

```sh
systemctl is-active pihole-FTL
pihole status
dig @INFRA_IP example.org
```

Run the DNS check from a LAN client with `dig` installed. Replace `INFRA_IP` with the reserved address. Open `http://infra.local/admin/` and confirm the query appears. Query a test domain from an enabled blocklist and look for a blocked entry in the log. Start with one manually configured test client before advertising the address over [router DHCP](router.md). Test IPv4 and IPv6 behavior on the intended clients.

[Installation](https://docs.pi-hole.net/main/basic-install/) · [Prerequisites](https://docs.pi-hole.net/main/prerequesites/)
