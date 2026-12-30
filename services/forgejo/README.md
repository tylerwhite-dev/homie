# Forgejo LTS

## Download and configure

Use [Forgejo 15 LTS](https://forgejo.org/releases/15.x/) with its own [PostgreSQL](../postgresql.md) service. Create a project in [OMV Compose](../openmediavault-compose.md) and set `APPDATA` to the NVMe appdata path. Set `FORGEJO_UID` and `FORGEJO_GID` to the service account's user and group IDs. Set distinct `POSTGRES_ADMIN_PASSWORD` and `FORGEJO_DB_PASSWORD` values locally. Create the Forgejo data directory and give that user and group ownership.

Copy [compose.yaml](compose.yaml) and [example.env](example.env) to the project directory. Name the local copy of the environment file `.env` and restrict its permissions. Enable the [Forgejo route](../traefik/README.md#enable-routes).

## Start and verify

1. Check the project and create its database using the [PostgreSQL guide](../postgresql.md#download-and-start). Start the full project in OMV.
2. Open `http://git.local/`. In the installation form confirm PostgreSQL and the server URL, and expand **Administrator Account Settings** to create the first administrator.
3. Create a private test repository. From a Git client on the LAN, clone the URL shown in Forgejo, add a commit, and push it. Confirm the commit appears in the browser and the repository persists across a restart.
4. The example uses Git over HTTP for the first LAN tests. The host keeps SSH on `homelab.local:22`. If you want Git over SSH, publish Forgejo's SSH server on a separate LAN port and check the clone URL Forgejo displays.

## Back up and test recovery

Keep the Compose file, protected `.env`, tested image versions, Forgejo's full `/data` directory and a PostgreSQL dump in the same backup set. Store a copy off Homelab. The data directory contains repositories, application configuration and other file-backed data. On a working instance, set `BACKUP_DIR` to a new empty, protected directory for this run on separate storage and `APPDATA` to the NVMe appdata path.

```sh
umask 077
sudo docker compose stop forgejo
sudo docker compose exec -T db pg_dump -U postgres -Fc forgejo > "$BACKUP_DIR/forgejo.dump"
sudo tar -C "$APPDATA" -cpf "$BACKUP_DIR/forgejo-data.tar" forgejo
sudo docker compose start forgejo
```

Check each command's exit status and resume Forgejo after the backup attempt. Keep the last successful backup until the new set is verified.

1. Copy the project files and backup set to an isolated test host or network. Install Docker and Compose CLI and prepare the [proxy network and route](../traefik/README.md). Use a test appdata path and the saved image versions. Preserve the service UID and GID.
2. Start only `db` and create the Forgejo role and an empty database using the [PostgreSQL guide](../postgresql.md#download-and-start). Restore the data directory under the test appdata path while Forgejo is stopped. Restore the dump to the empty database.

   ```sh
   sudo tar -C "$APPDATA" -xpf "$BACKUP_DIR/forgejo-data.tar"
   sudo docker compose exec -T db pg_restore -U postgres --dbname=forgejo \
     --exit-on-error --no-owner --no-acl --role=forgejo < "$BACKUP_DIR/forgejo.dump"
   sudo docker compose up -d
   ```

3. Sign in, clone a private repository and verify a known commit, an issue and an attachment if used. Push a test commit to the isolated copy. Record the backup date, image versions and restore result.

[Forgejo Docker installation](https://forgejo.org/docs/v15.0/admin/installation/docker/)
