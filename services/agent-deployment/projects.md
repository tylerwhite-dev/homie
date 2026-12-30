# Project deployment

## Start a project in OMV

Use [OMV Compose](../openmediavault-compose.md) for Homelab projects except Immich. Use the [Compose CLI workflow](../docker.md#run-a-project) for [Immich](../immich/README.md) and [Uptime Kuma](../uptime-kuma/README.md). The [service guides](../../README.md#deployment-guides) contain the settings for each project.

1. In **Services → Compose → Files**, open the existing entry or create one for the service. Put the Compose YAML in the file editor and the local values from the environment template in the environment editor. Save the project. Put any additional files in the locations specified by its YAML.
2. Select **Check**, then **Pull**. Confirm the volumes point to the intended storage and the service has the required access. For Nextcloud or Forgejo, [prepare the database](#prepare-postgresql-for-nextcloud-and-forgejo) before starting the application.
3. Select **Up**, then check the status and logs. Verify the service by its normal LAN address before starting anything that relies on it.

For a one-off command over SSH, use the same project as OMV. If the installed plugin provides `omv-compose-run`, use the exact entry name shown in OMV. This example shows how to verify the generated arguments for Nextcloud and start only its database container.

```sh
sudo omv-compose-run --dry-run nextcloud config --quiet
sudo omv-compose-run nextcloud up -d db
```

With an older plugin, inspect the files OMV generated and use the same project directory, Compose files and environment files when calling `docker compose` over SSH. For a running stack, use `sudo docker compose ls --all` to confirm the project identity. Pause if the project or files cannot be identified. See the [OMV command documentation](https://github.com/OpenMediaVault-Plugin-Developers/openmediavault-compose/blob/main/usr/sbin/omv-compose-run).

## Prepare PostgreSQL for Nextcloud and Forgejo

Run these checks in each application's own project. For OMV, use the same command prefix as above, for example `sudo omv-compose-run nextcloud exec db psql -U postgres -d postgres`.

1. Start just `db` with `docker compose up -d db`. Wait for `docker compose exec db pg_isready -h 127.0.0.1 -U postgres` to report that it accepts connections. A healthy server can still be missing the application database.
2. Open `docker compose exec db psql -U postgres -d postgres`. Run the following read-only checks, substituting `forgejo` in the Forgejo project.

```sql
SELECT rolname, rolcanlogin FROM pg_roles WHERE rolname = 'nextcloud';
SELECT datname, pg_get_userbyid(datdba) AS owner
FROM pg_database WHERE datname = 'nextcloud';
```

3. If both are missing from a confirmed fresh project, follow the [PostgreSQL first-run SQL](../postgresql.md#download-and-start). If a login role already exists and the database is missing, verify its saved credential against the `postgres` database over TCP before creating the missing application database with that role as owner. If the database and role already exist, verify ownership and login before proceeding. Pause on conflicting ownership, a role without login, or a credential mismatch. Retrying installation must preserve existing data and credentials.
4. Run the [application-role connection check](../postgresql.md#verify) against the application database before starting the whole project. Enter the password at the prompt. After installation, verify that the application can write data and keep port 5432 unpublished.

## Schedule Nextcloud background jobs

Run the [Nextcloud cron command](../nextcloud/README.md#start) once manually after completing the web installer. Check for an existing schedule for this same project. If none exists, set **Cron** in the application and install a single five-minute job on Homelab. For a root-owned file under `/etc/cron.d/`, the line below is a template. Confirm the Docker binary and replace the project name and all file paths with absolute values from OMV. Keep the line as one entry.

```cron
*/5 * * * * root /usr/bin/docker compose -p PROJECT_NAME --project-directory "PROJECT_DIR" -f "COMPOSE_FILE" --env-file "ENV_FILE" exec -T --user www-data app php -f /var/www/html/cron.php
```

Confirm the host cron service is active and the last background run updates in the Nextcloud admin UI. If the app is intentionally stopped because the disk is unavailable, investigate the storage check before starting it.

## Enable the Kuma HTTPS monitor

After Nextcloud passes TLS checks, copy just the public CA certificate to `certs/rootCA.pem` in the actual Kuma project on Infra. Copy [kuma-https.override.yaml](kuma-https.override.yaml) to that project as `compose.override.yaml`. If a local override already exists, merge the relevant settings and validate the combined configuration before recreating the service. Add `HOMELAB_IP` from the DHCP reservation to Kuma's local `.env`.

Run `sudo docker compose config --quiet` and `sudo docker compose up -d kuma`. Then verify the endpoint using the same container and URL as the monitor.

```sh
sudo docker compose exec -T kuma node -e '
  const https = require("node:https");
  https.get("https://cloud.local/status.php", res => {
    let body = "";
    res.setEncoding("utf8");
    res.on("data", chunk => body += chunk);
    res.on("end", () => {
      try {
        const status = JSON.parse(body);
        if (res.statusCode !== 200 || status.installed !== true || status.maintenance !== false) {
          throw new Error("Nextcloud is not ready");
        }
        console.log("Nextcloud HTTPS is ready");
      } catch (error) {
        console.error(error.message);
        process.exitCode = 1;
      }
    });
  }).on("error", error => { console.error(error.message); process.exitCode = 1; });
'
```

Configure the [Kuma monitors](../uptime-kuma/README.md#initial-monitors) after this check. The local host mapping pins `cloud.local` inside Kuma to the Homelab reservation. Check mDNS separately from a LAN client. Enable the backup Push monitor only after a real backup job can signal success. Confirm alert delivery using the chosen channel.
