# Deployment acceptance checks

Run server checks first, then test access from a separate LAN device. Use disposable data. Verify each test writes to the intended storage and clean up only the test data you created. Record a check as blocked if the required client is unavailable or pending if the test is scheduled for later.

## Hosts and infrastructure

| Component | Evidence to record |
|---|---|
| Debian, Infra and SSH | Expected hostnames and architectures, verified host keys, successful SSH key login and sudo by IP on each node. |
| Router and DHCP | Both Ethernet MACs receive the intended reservations. OMV and SSH work by IP. Confirm Pi-hole DNS on a test client before any LAN-wide change. |
| OMV and OMV-Extras | OMV signs in on Homelab port 8080, the OMV-Extras package is installed and the Docker repository is enabled. Record the Compose Files shared folder and project location. |
| Docker and OMV Compose | Docker Engine responds, Compose reports its version, and the intended project passes **Check** or `config --quiet` with its local settings. Logs and project status refer to the same deployment. |
| Avahi and docker-mdns | From another LAN device, both node names and a published app alias such as `nas.local` resolve to the expected addresses. Use the [Avahi guide](../avahi.md#verify) and test application URLs independently. |
| Traefik | The NAS route returns the OMV login page or its redirect. Test once with `curl --resolve` and once using LAN name resolution. Record the configured and observed Traefik address on `proxy`. Check the leaf certificate and chain for every HTTPS route in use. |
| USB SSD and SMB/NFS | `findmnt` reports the expected UUID and exact mountpoint. An authorized client can perform the intended SMB or NFS operation on a disposable file. A read-only SMB account or NFS export denies writes. Follow the [share checks](../smb-nfs.md#verify). |
| Pi-hole | A LAN client queried against Infra's IP gets an answer for an allowed name, a configured test domain is blocked and both queries appear in Pi-hole. Check default client DNS only after authorized router changes. |
| DAS and UPS/NUT | When selected and available, follow the [storage migration](../storage.md#later-add-the-das-and-mergerfs) and [commissioning checks](../ups.md#commission-and-verify). Require observed results before enabling unattended shutdown, outlet switching or mount-dependent startup. |

## Application checks

| Service | Acceptance criteria |
|---|---|
| PostgreSQL and Redis | Each application role can connect to its own database and ownership is correct. The database and cache ports are unpublished. Nextcloud Redis responds with `PONG` and Nextcloud reports Redis file locking. |
| Nextcloud | With certificate verification enabled, `GET https://cloud.local/status.php` reports `installed: true` and `maintenance: false`. Check the configured data directory and underlying SSD mount. Upload, download and delete a disposable file with a test account. Check the last cron run. For groupware, complete the [client tests](../nextcloud-clients.md#verify-before-migration) with test calendar and contact data. |
| Forgejo | Sign in through `git.local`, create a private test repository, clone it and push a commit from a LAN client. Confirm it persists after restart when the restart test is authorized. Track the [isolated restore drill](../forgejo/README.md#back-up-and-test-recovery) separately. |
| Syncthing | Pair a LAN test client, confirm a direct connection and observe a disposable file propagate to the intended SSD folder. Check deletion behavior for the selected folder mode. |
| RustDesk | Both servers run, and two approved LAN clients register with the server's public key. Verify a direct session and, with a client that supports forcing relay, a relay session. |
| Home Assistant | Sign in through `ha.local`, confirm a live dashboard update and test an approved LAN integration or harmless automation. Mark companion app checks pending when a phone is unavailable. |
| Immich | With verified TLS, sign in through `photos.local`, upload a test photo and video and verify playback and writes to the intended SSD. Test mobile upload on each intended OS before migrating the main library. Verify a sample restore separately. |
| Jellyfin | Confirm the actual Traefik IP is in **Known Proxies**. Sign in through `media.local`, scan a sample library and play a test file on a LAN client. Record direct play, direct stream or transcoding. Check subtitles and resume on intended clients. See the [Jellyfin proxy guide](https://jellyfin.org/docs/general/post-install/networking/reverse-proxy/). |
| Homepage | Open `home.local` and follow each displayed link to the corresponding deployed service. |
| Uptime Kuma | Open Kuma on Infra. Confirm SSH, DNS and Nextcloud monitors become healthy as each target is deployed. Test one notification on the chosen channel. During an authorized test window, confirm the applicable monitor shows both outage and recovery. Verify backup notifications only after the actual backup job is running. |

## Resume safely

- **Works by IP with the hostname supplied to the request, fails by name** — Check Avahi, publisher logs and multicast on the test client's LAN. For HTTPS use `curl --cacert` with the public CA and retain the hostname when testing with `--resolve`.
- **Name resolves but the proxy returns an error** — Check the selected route file, entry point and upstream alias or host port. Look at Traefik and application logs before changing network settings.
- **Database server is healthy but setup fails** — Check the requested database, role, owner and saved credential. Continue only after verifying the application-role connection.
- **Expected data is absent** — Check the exact SSD mount and UUID before starting writes, changing permissions or scanning the library. Keep the affected workload stopped if the filesystem is wrong.
- **Expected service is running but a client fails** — Check the client's DNS, CA trust and account settings. Keep that client check pending until it passes.

After an authorized reboot, verify SSH, Docker and the status of services that should restart automatically. On Homelab, verify the expected SSD mount again before starting its dependent services. Repeat the LAN checks for the restarted services. Before moving a primary file or photo library, verify that a backup can be restored into a separate test instance.
