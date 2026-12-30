# LAN HTTPS for cloud.local

The plan has no public domain, so use a private CA on a trusted administration computer. Each [Nextcloud](nextcloud.md) client needs to trust the CA's public certificate. Some Android apps require you to add the CA in the app. Others reject user-installed CAs. Test with the official Nextcloud app and DAVx⁵ before moving primary accounts.

## Download and issue a certificate

Install [mkcert](https://github.com/FiloSottile/mkcert#installation) on the trusted administration computer. Set `CAROOT` to a separate directory outside the repository. Run these commands in a POSIX shell. They write the server certificate and its private key to the current directory.

```sh
export CAROOT="$HOME/.local/share/homie-ca"
mkcert -cert-file cloud.local.pem -key-file cloud.local-key.pem cloud.local
mkcert -CAROOT
```

Keep `rootCA-key.pem` private on the issuing computer and protect its backup. Distribute only `rootCA.pem` to clients. Transfer the leaf certificate and its private key to the `certs` directory in the actual Traefik project through SSH. Restrict key access to the administrator and Traefik. Keep all private key files outside version control.

## Configure Traefik

In the existing [Traefik](traefik.md) Compose project, add TCP port mapping `443:443`, the flags `--entrypoints.websecure.address=:443` and `--entrypoints.web.asdefault=true`, and a read-only mount `./certs:/etc/traefik/certs:ro`. Add `dynamic/cloud-tls.yaml` beside the existing routes.

```yaml
tls:
  certificates:
    - certFile: /etc/traefik/certs/cloud.local.pem
      keyFile: /etc/traefik/certs/cloud.local-key.pem
```

Apply the changes in OMV and recreate Traefik. Note its address on the `proxy` network. Nextcloud uses that address for its trusted proxy setting. The [Nextcloud Compose labels](nextcloud.md#download-and-configure) set its router to `websecure` and enable TLS.

## Install trust and verify

- On Windows, import the CA certificate into Trusted Root Certification Authorities for the client account. Check the browser and the Nextcloud desktop client separately.
- On macOS, import the certificate into Keychain Access and enable trust for the CA. Test the browser, Calendar and Contacts.
- On Linux, use the distribution's CA store. On Debian, copy `rootCA.pem` as a `.crt` file to `/usr/local/share/ca-certificates/` and run `sudo update-ca-certificates`. Check browsers or apps with their own store.
- On iOS, install the certificate profile and enable full trust under **Settings → General → About → Certificate Trust Settings**. Verify Safari, Nextcloud, and the native DAV accounts.
- On Android, install the CA via system security settings and test the browser, Nextcloud, and DAVx⁵ individually. Import the CA through app-supported trust settings if available.

Before signing in, compare the received CA certificate with the original through a trusted channel. Run `curl --cacert rootCA.pem https://cloud.local/status.php` from a LAN client and then open the HTTPS URL in the installed apps without bypassing certificate errors. Check the leaf expiry using `openssl x509 -in cloud.local.pem -noout -dates` and schedule renewal before it expires. When you replace the certificate files, reload Traefik and check that it serves the new certificate.

[mkcert and client trust](https://github.com/FiloSottile/mkcert) · [Apple certificate trust](https://support.apple.com/en-ie/102390) · [Traefik TLS certificates](https://doc.traefik.io/traefik/reference/routing-configuration/http/tls/tls-certificates/)
