# Backup deployment guide

Read the [backup agent rules](AGENTS.md) before deployment. Use the [backup and recovery plan](README.md) for storage, data coverage, retention and recovery. Use the [service deployment instructions](../services/AGENTS.md) for host access and changes to deployed services. The procedure and templates still need validation on the target hosts.

## 1. Discover the deployment

1. Use the [host preparation guide](../services/agent-deployment/bootstrap.md#obtain-access) to verify SSH identity and sudo access. Copy [inventory.example.yaml](inventory.example.yaml) outside the repository. Record the approved scope, existing destination, services to protect and the maintenance window. Discover values from the hosts before asking for input. Ask about choices that require the operator, such as a destination that has not been selected or a disk that needs to be attached.
2. Inspect existing backup jobs and repositories before installing anything. Check `systemctl list-timers --all`, `restic version`, `lsblk`, `findmnt` and `docker compose ls --all`. Identify the real Compose project names, generated files, service names, environment files and bind mounts. Use the [OMV Compose command workflow](../services/agent-deployment/projects.md#start-a-project-in-omv). Use `config --quiet` to validate project files, and avoid printing expanded configuration containing secrets.
3. Inventory the actual sources from [what to back up](README.md#what-to-back-up). For mergerfs, record both the pool mount and the expected backing filesystems. A mounted pool with a missing branch can look like missing user files. Record which applications or SMB/NFS clients can write to each source, and how to suspend those writers when a consistent copy requires it. Record the first-run size, available destination and staging space, and the units used for automated service starts.
4. Pause the affected work if the repository cannot be identified, a mount differs from the inventory, or the selected method would interrupt a service outside the authorized window. Continue read-only discovery and test data work independently. Confirm authorization before formatting a disk, changing an existing repository, pruning snapshots or stopping live writers if the current request does not already cover that action.

## 2. Prepare and test the repository

1. Install restic on Homelab if needed and record its version. For USB, check the exact mount point and UUID. For SFTP, provision or reuse the restricted account, pin the verified host key, and test noninteractive access as the account that will run restic. Check that the remote repository directory is inaccessible when its expected disk is absent. If the storage is managed by someone else, obtain confirmation of that property and test against a disposable repository where possible.
2. Store the repository password, SSH material and Kuma Push URL in separate protected files outside Git. Save recovery credentials independently of Homelab. Inspect a known existing repository with `restic snapshots` and confirm its identity. An access error can mean bad credentials, an absent disk or the wrong location. Initialize with `restic init` only after verifying that the intended destination is new and empty.
3. In a separate test directory, write a disposable file and record its checksum. Back it up, restore the exact snapshot ID to a new directory and compare the checksum. For these commands, set `RESTIC_REPOSITORY` and `RESTIC_PASSWORD_FILE` in the protected execution context described in the [restic setup guide](https://restic.readthedocs.io/en/stable/030_preparing_a_new_repo.html). Adapt the paths and use the exact snapshot ID from the backup output.

   ```sh
   restic backup --tag commissioning /var/lib/homelab-backup/test-input
   restic snapshots --tag commissioning
   restic restore SNAPSHOT_ID --target /var/lib/homelab-backup/test-restore
   restic check
   ```

## 3. Install the backup job

Configure [restic and systemd for regular files and completed exports](file-backup.md) from the verified inventory, or reuse an existing equivalent job. Follow the [application recovery-set procedure](README.md#prepare-application-recovery-sets) to prepare matching database dumps and files. Keep the job and configuration recoverable from the backup. Keep the SFTP account on the destination restricted to the repository.

- **Validate before writing.** Take one host-local lock for all backup and repository maintenance jobs targeting the nightly repository. Check each required mount and expected source directory. Verify the destination is the intended repository. Treat a missing filesystem, empty mount stub, unexpected pool branch or inadequate free space as a failed prerequisite for the affected set. Preserve prior recovery points.
- **Capture sets.** For each app, record its initial running or maintenance state before changing it. Keep the database running while taking a logical dump with the app's documented tooling. Use noninteractive Compose calls with `exec -T` for dumps. For Forgejo and Nextcloud custom-format dumps, verify the exit status and use a compatible `pg_restore --list` before including the file. For Immich, use the commands published for the installed release. Capture the matching files as described in the [backup plan](README.md#run-and-monitor-the-backup). Ensure the first capture fits the maintenance window or pre-stage the bulk files, then reconcile the staging copy with the writers stopped before taking the snapshot.
- **Resume on success or failure.** Give any application export job cleanup for normal errors and termination. Undo only the maintenance changes this run made. Leave intentionally stopped services stopped and existing maintenance mode in place. Keep a durable record of temporary changes so a later run can detect an interruption that bypassed cleanup. Restore the prior service state only after rechecking the mounts and current state. Log and report failures, including a failed restart.
- **Record completion.** Record each successful snapshot ID after verifying the expected contents. The `files` tag also identifies incomplete snapshots. Use recorded successful IDs for restores and copies, and record destination IDs when copying between repositories.
- **Report and retain.** Send the Kuma heartbeat only once all required sets and service health checks succeed. Give the heartbeat request a finite timeout. Use a protected config file to supply the Push URL so its token stays out of command arguments and logs. Verify delivery through Kuma. Run retention separately and preview it for each set with `restic forget --dry-run`. Confirm approved snapshot IDs and an available offline copy before destructive maintenance. Record the result of `restic check` after pruning.

## 4. Commission and hand over

Perform failure tests on disposable data or during an authorized window. Do not disconnect a production source disk to simulate a missing mount.

| Check | Evidence to record |
|---|---|
| USB or SFTP identity | Verified repository location and ID, expected mount or host key, and successful backup and checksum restore. |
| Missing source or destination | A missing test source mount, unmounted test destination or unavailable test SFTP endpoint fails the affected set. No writes land on an underlying mount stub, no prior snapshot is removed and no success heartbeat is sent. |
| Application recovery | Restore the first protected app into an isolated location without real client sync. Use the [recovery procedure](README.md#recover-on-a-replacement-host). Prefer Forgejo when it is in scope. For other sets, record which restore drills passed and which are pending. |
| Job and service health | Run the actual unit in the intended environment. Verify required snapshot IDs, service health after capture, and cleanup after an induced failure with disposable data. Verify the next scheduled run. |
| Kuma notification | One successful heartbeat and one missed-heartbeat alert delivered to the chosen channel. |
| Offline repository | Verify the disk identity before copying. Copy recorded snapshot IDs, run `restic check`, and restore a sample using only the offline repository and independently stored credentials. Record the operator responsible for reconnecting and taking the disk offsite. |

Report which sets are covered, what ran, exact restore results, measured durations, and the enabled schedule. Use **passed**, **failed**, **blocked**, **pending**, or **not requested** for each check. Record the deployed script, unit and configuration paths without exposing credentials. Mark the first scheduled run and offsite rotation as pending until observed if only a manual run has passed. Preserve working backup artifacts when resuming or rolling back a deployment.
