# Home router and DHCP

## Prepare

Use the router's built-in web interface. On a connected client, find the router's address under the default gateway in `ipconfig` on Windows or `ip route` on Linux. Record the current DHCP pool, gateway and DNS settings. Locate the DHCP reservation and DNS settings using the router's documentation.

## Configure

1. Keep Ethernet clients and the test Wi-Fi clients on the main home segment. Keep DHCP on the home router.
2. Create a DHCP reservation for Infra's Ethernet MAC address. Leave Homelab on ordinary DHCP. Use the reserved Infra IP in the [Pi-hole guide](pi-hole.md).
3. After testing Pi-hole with one client, set the primary segment's DHCP DNS to the Infra address and renew client leases. Check IPv6 DNS announcements and client encrypted DNS settings if queries bypass Pi-hole. Record the original DHCP DNS settings so they can be restored if Infra is offline.
4. Keep these services LAN-only. Check that the router has no forwarding or automatic mappings for their ports.

## Verify

Reboot Infra and confirm its Ethernet address stays the same. Renew a client's DHCP lease. Check that it received Infra's DNS address and that Pi-hole logs the client's queries. Test an application `.local` URL separately. During an agreed test window, stop Pi-hole briefly and check that local mDNS names still work. Restore DNS and verify upstream lookups resume. A single Pi-hole leaves Internet DNS dependent on Infra while clients use it.
