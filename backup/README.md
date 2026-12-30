# Homelab backups

This is the proposed backup and recovery procedure. Commission it with test data before relying on it for primary storage.

For agent-led setup, use the [agent rules](AGENTS.md), [deployment guide](deployment.md) and [inventory template](inventory.example.yaml).

For regular files and completed application exports, use the [file backup guide](file-backup.md) to configure `paths.txt` and a dedicated systemd timer.

## Backup destinations

Run restic on Homelab. Use one of these destinations for the nightly repository:

| Destination | Setup |
|---|---|
| External USB disk | Use a separate physical disk outside the application DAS and mergerfs pool. Use ext4 for a Linux-only disk. Record its UUID and mount point. Verify them with `findmnt` before every run. Put the repository in a directory on the mounted filesystem and keep the unmounted path unwritable to the backup process. |
| Network disk | Use restic's SFTP backend with a reserved LAN address or stable name, a verified SSH host key, and a dedicated account and key restricted to the repository. On the storage host, verify the expected filesystem is mounted and configure the repository path so it becomes inaccessible when the disk is absent. Test a failed connection and a missing disk separately. |

Keep a second restic repository on a disk stored offline and outside the home. Update it weekly with the latest successful snapshots for irreplaceable data. Use `restic copy` with explicit snapshot IDs. Initialize the second repository with the first repository's chunker parameters as described in the [restic copy guide](https://restic.readthedocs.io/en/stable/045_working_with_repos.html#copying-snapshots-between-repositories). Check the destination snapshot list and disconnect the disk after the copy and check finish.

Size both disks for the selected data, retained versions and room for repository maintenance. Measure the first backup, weekly growth and a representative restore before committing to a nightly window. Use an enclosure with adequate power and stable connectivity. Keep repository passwords and recovery instructions accessible when Homelab and Forgejo are down. Store automation credentials in files with restricted permissions outside Git. See [restic repository setup](https://restic.readthedocs.io/en/stable/030_preparing_a_new_repo.html).

## What to back up

Resolve the real Compose, appdata and storage paths in OMV using the [storage layout](../architecture.md#data-placement) and [mount checks](../services/storage.md#starting-storage-dependent-projects).

| Data | Recovery set |
|---|---|
| Forgejo | PostgreSQL dump and the entire `/data` bind mount, including repositories, configuration and attachments. Follow the [Forgejo recovery guide](../services/forgejo/README.md#back-up-and-test-recovery). |
| Nextcloud | PostgreSQL dump, the `/var/www/html` bind mount and the `cloud` data directory. Enable maintenance mode and pause any separate jobs that can write to the data or database. Follow the [Nextcloud backup guide](https://docs.nextcloud.com/server/stable/admin_manual/maintenance/backup.html). |
| Immich | Database dump using the procedure for the deployed Immich release, the full `UPLOAD_LOCATION` and any external libraries whose originals exist only here. Record all external library mount paths. Stop writers while capturing the database and assets. Follow the [Immich backup guide](https://docs.immich.app/administration/backup-and-restore/). |
| Home Assistant | The full `/config` directory, including SQLite history. Stop the container while copying it, or use a completed Home Assistant backup with history included and keep its recovery key. |
| Other service state | Syncthing configuration and device keys, RustDesk keys and data, Jellyfin configuration, and local Homepage configuration. Stop services with live file-backed databases while capturing them unless the service provides a consistent export. Save Pi-hole settings and verified backups of Uptime Kuma's data from Infra after changes and at least weekly. |
| Files on the DAS | Documents, archives, synchronized folders and media that would be hard to replace. Treat Nextcloud and Immich data as part of their application sets above. Use a separate list for optional, replaceable media. |
| Deployment and access | Compose files, tested image versions, protected `.env` files, Traefik routes and certificate files, and the settings needed to recreate OMV shares. Record disk UUIDs, mount points, SMB/NFS permissions, service UID/GID values and network reservations. Keep a protected copy of the private CA backup with its issuing system. See [Compose recovery](../services/openmediavault-compose.md#preserve-a-project-for-recovery) and [LAN HTTPS](../services/nextcloud-https.md). |

Use logical database dumps in the application sets. Exclude live PostgreSQL data directories, Docker image layers, and confirmed rebuildable cache and transcode directories. Keep any media or application state whose replacement has not been tested or documented.

## Run and monitor the backup

1. **Start manually.** Install restic on Homelab, initialize the nightly repository, and test a small file backup and restore. Verify every required source mount and the destination before preparing a backup. Test that the process stops if a source filesystem is missing, even if its mount-point directory still exists.
2. **Capture each application separately.** Work through the deployed services one at a time. Stop its writers, create the database dump in a private staging directory, and check the dump command's exit status. Keep the matching dump, files and configuration in the same restic snapshot. With live bind mounts, keep writers stopped until the snapshot finishes. If that window is too long, capture a consistent local staging copy while writers are stopped and run restic against the staging copy after resuming the service. Provision space for staging before choosing this approach. Recheck the service after leaving maintenance mode or restarting it, including after a failed backup attempt.
3. **Record successful snapshots.** Use stable tags for each service or file set. Record the timestamp, repository, snapshot ID and image versions for each completed set. Count a set as complete only after restic exits successfully and the snapshot contains the expected inputs. An incomplete snapshot can exist after a source read error. Select only recorded, successful IDs when copying to the offline disk or choosing a recovery point. See [restic exit codes](https://restic.readthedocs.io/en/stable/040_backup.html#exit-status-codes).
4. **Schedule nightly runs.** After a manual backup and restore succeed, use a `systemd` service and timer on Homelab. Serialize backup runs and repository maintenance. Send the [Uptime Kuma Push heartbeat](../services/uptime-kuma/README.md#initial-monitors) only after all required sets complete and services resume. Start with a 30-hour alert and test it by skipping a heartbeat. Keep credentials and the Push URL out of logs.
5. **Keep and test recovery points.** Start with 14 daily, 8 weekly and 6 monthly snapshots per set in the nightly repository. Keep 8 weekly and 6 monthly snapshots per set on the offline disk. Preview each retention policy with `restic forget --dry-run` before enabling deletion. Run `prune` outside the backup window, with the offline copy available, and run `restic check` afterward. Each month, read a portion of the repository with `restic check --read-data-subset` and restore sample files to a separate directory. See [retention](https://restic.readthedocs.io/en/stable/060_forget.html) and [repository checks](https://restic.readthedocs.io/en/stable/045_working_with_repos.html#checking-integrity-and-consistency).

The initial targets are up to 24 hours of data loss if a nightly run succeeds and the nightly repository survives, and up to one week if recovery depends on the offline disk. Measure restore time with the actual dataset and connection.

## Prepare application recovery sets

Use the application-specific guides in [what to back up](#what-to-back-up) to create complete recovery sets. For example, follow the [Forgejo procedure](../services/forgejo/README.md#back-up-and-test-recovery) to capture its PostgreSQL dump and file archive while writes are paused. Validate those files and stage them together in a protected directory before exposing the completed set to the [file backup job](file-backup.md).

Keep export work in progress outside the source list. Coordinate export publication and repository maintenance with the file backup job using the lock at `/var/lib/homelab-backup/backup.lock`. Verify the application's recovery procedure separately from the nightly file job.

## Recover on a replacement host

1. Retrieve the recovery instructions and repository credentials independently of Homelab. Install Debian, OMV and Docker Compose using the [deployment plan](../architecture.md#deployment-plan). Connect the surviving DAS or prepare replacement storage. Verify mount points, permissions and filesystem identity before starting any storage-dependent project.
2. Open the backup repository and select the successful snapshot ID for each service. Restore into separate paths first. Restore configuration, secrets and files with the expected ownership. If the surviving DAS has data newer than the dump, preserve it and check it against the matching backup before letting the application or its clients write to it.
3. Use the saved image versions. Create the required application roles and empty databases as documented in the service guides. Restore the matching dump and files before starting the application. Restore one project at a time and verify it directly before re-enabling routes, sync clients and scheduled jobs.
4. Test Forgejo first on an isolated host or network. Sign in, clone a private repository and verify a known commit and attachment. For Nextcloud, verify file access and DAV data. For Immich, open restored originals and play a video. For Home Assistant, check a dashboard, history and a safe test automation. Record elapsed time and any recovery steps the backup did not cover.
