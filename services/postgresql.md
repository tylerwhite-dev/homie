# PostgreSQL for Nextcloud and Forgejo

## Download and start

Use `postgres:17` from the [official PostgreSQL image](https://hub.docker.com/_/postgres). The [Nextcloud](nextcloud/README.md) and [Forgejo](forgejo/README.md) projects each include their own `db` service and private backend network. Keep both data directories on NVMe. Leave port 5432 unpublished. The examples use PostgreSQL 17's `/var/lib/postgresql/data`. Moving to a different major version requires a database migration.

For a new project, fill in all required environment values, then start only the `db` service from the project directory.

```sh
sudo docker compose up -d db
sudo docker compose exec db pg_isready -U postgres
sudo docker compose exec db psql -U postgres -d postgres
```

Inside `psql`, create the application role and database. Substitute `forgejo` in all three lines for the Forgejo project. `\password` prompts for the same application password entered in that project's environment.

```sql
CREATE ROLE nextcloud LOGIN;
\password nextcloud
CREATE DATABASE nextcloud OWNER nextcloud;
```

Exit with `\q`. The PostgreSQL bootstrap password and application-role password are separate. On an existing installation, inspect roles and database ownership before applying these first-run commands. Changes to the container's bootstrap environment do not rotate an existing database password.

## Verify

Run the following command, entering the application password when prompted. Use `forgejo` for both name arguments in the Forgejo project.

```sh
sudo docker compose exec db psql -h 127.0.0.1 -U nextcloud -d nextcloud -W -c 'select current_user, current_database();'
```

The query should return the application role and database you used. Run `sudo docker compose ps db` and check for a healthy container with port 5432 unpublished. Then run the application's read/write check.
