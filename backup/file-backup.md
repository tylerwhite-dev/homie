# File backups with restic and systemd

Use this procedure for regular files and completed, consistent application exports. Use the [application backup procedure](README.md#run-and-monitor-the-backup) when live databases, writers and matching files need to be coordinated. Follow the [backup agent rules](AGENTS.md) and record actual paths and mount identities in the local [backup inventory](inventory.example.yaml).

## Create the file list

1. Discover each selected directory's actual path and containing filesystem on Homelab. Check `findmnt --target PATH` for the containing mount and `findmnt --mountpoint MOUNT` for its exact identity. For mergerfs, record the pool's mount source and type and every expected branch UUID. Use the [repository preparation checks](deployment.md#2-prepare-and-test-the-repository) for the approved USB or SFTP destination.
2. Create `/etc/homelab-backup/paths.txt` as a root-owned UTF-8 text file with one absolute, literal path per line. Use a final newline and omit quotes, comments, wildcards and trailing spaces. Replace the examples with the observed paths. Include only completed exports, and keep the live database directories, backup repository and restic cache out of this list.

   ```text
   /srv/dev-disk-by-uuid-REPLACE_ME/documents
   /srv/dev-disk-by-uuid-REPLACE_ME/archives
   /srv/exports/completed
   ```

3. Use `--files-from-verbatim` to preserve literal paths and `--one-file-system` to keep restic from descending into other filesystems. List nested mounts as separate sources when they are in scope. Confirm that each listed source is readable to the service account and that every required filesystem has a mount check in the unit. See [restic source lists](https://restic.readthedocs.io/en/stable/040_backup.html#including-files).

## Configure the job

Use `homelab-files-backup.service` and `homelab-files-backup.timer` for this file set. Inspect existing timers first. Change overlapping jobs only after the new job passes commissioning. Jobs targeting the nightly repository share the same host lock.

Create root-owned `/etc/homelab-backup/files.env` with mode `0600`. Use the full repository ID from `restic cat config` after verifying the destination. Keep the password in the separate protected file named here. For SFTP use `sftp:SSH_ALIAS:/absolute/path` and the unit account's verified SSH configuration. The SFTP repository path must be unavailable when its backing disk is absent.

```ini
RESTIC_REPOSITORY=/srv/backup-usb/restic
RESTIC_PASSWORD_FILE=/etc/homelab-backup/repository-password
EXPECTED_REPOSITORY_ID=REPLACE_WITH_FULL_RESTIC_REPOSITORY_ID
```

Install the adapted units under `/etc/systemd/system/` with mode `0644`. Verify the executable locations on the target and install the required tools, including restic, util-linux and jq. The following service shows one source SSD and a separate USB destination. Replace their paths and UUIDs. Repeat the checks for all required source mounts. For mergerfs, check the exact pool mount with `findmnt --mountpoint` and compare its observed source and filesystem type, then check every branch UUID. For an SFTP destination, omit only the local destination UUID check.

```ini
[Unit]
Description=Back up selected Homelab files with restic
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
EnvironmentFile=/etc/homelab-backup/files.env
StateDirectory=homelab-backup
StateDirectoryMode=0700
UMask=0077
TimeoutStartSec=3h
ExecStart=:/usr/bin/flock --nonblock /var/lib/homelab-backup/backup.lock /bin/sh -eu -c ' \
    check_uuid() { \
        actual=$(/usr/bin/findmnt --noheadings --raw --output UUID --mountpoint "$1") && \
        test "$actual" = "$2" || { echo "Missing or unexpected filesystem at $1" >&2; exit 1; }; \
    }; \
    check_mounts() { \
        check_uuid /srv/dev-disk-by-uuid-REPLACE_ME REPLACE_WITH_SOURCE_UUID; \
        check_uuid /srv/backup-usb REPLACE_WITH_BACKUP_UUID; \
    }; \
    check_mounts; \
    test -s /etc/homelab-backup/paths.txt; \
    repo_config=$(/usr/bin/restic cat config); \
    printf "%%s" "$repo_config" | /usr/bin/jq -e ".id == env.EXPECTED_REPOSITORY_ID" >/dev/null; \
    /usr/bin/restic backup --tag files --one-file-system --files-from-verbatim /etc/homelab-backup/paths.txt; \
    check_mounts'
```

The `:` prefix leaves shell variables for `/bin/sh` to expand, and `%%` passes a literal percent sign through systemd to `printf`. The lock covers destination verification, the backup and the final mount check. If lock acquisition fails, the unit fails and can be retried after the other job completes. See [systemd command lines](https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html#Command%20lines).

```ini
[Unit]
Description=Back up selected Homelab files overnight

[Timer]
OnCalendar=*-*-* 01:00:00
Persistent=false

[Install]
WantedBy=timers.target
```

Adjust the calendar and timeout to the tested window and host time zone. Leave enough time between the file and application jobs for expected runtime.

## Commission and monitor

1. Run `systemd-analyze verify` on both units and check the calendar with `systemd-analyze calendar`. Reload systemd, then run `sudo systemctl start homelab-files-backup.service` manually and inspect `journalctl -u homelab-files-backup.service`. Treat every nonzero restic exit, including a partial snapshot, as failure.
2. Record the snapshot ID from the successful run. Inspect it with `restic ls SNAPSHOT_ID` and restore a sample to a separate directory. Compare checksums. On disposable test storage, simulate an incorrect mount or repository ID and confirm that the unit fails. Use recorded successful IDs when restoring or copying snapshots offsite. The `files` tag identifies the set and may also appear on partial snapshots.
3. Enable the timer with `sudo systemctl enable --now homelab-files-backup.timer` and verify the next run. If using Kuma, give this job its own Push monitor and add `ExecStartPost=/usr/bin/curl --disable --config /etc/homelab-backup/files-kuma.curl --fail --silent --max-time 10 --output /dev/null` to the service after the manual checks pass. Store that monitor's URL in the protected curl config and verify a successful heartbeat and a missed-run alert. Preserve the existing application backup monitor for its own job.
