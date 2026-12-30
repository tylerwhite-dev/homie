# Backup agent rules

Follow the [backup deployment guide](deployment.md) for setup and [commissioning](deployment.md#4-commission-and-hand-over). Use the [backup and recovery plan](README.md) for data coverage, retention and restore.

For regular files and completed exports, use the [file backup guide](file-backup.md) to create the restic source list and systemd job.

- Verify the actual repository, source mounts and any mergerfs branches before writing. Reuse an existing job when it meets the plan. Preserve previous recovery points and keep credential values out of the repository and logs.
- Format disks, prune snapshots or pause live writers only when the operator's authorization covers the action. Work within the approved maintenance window. Recheck mounts before restoring any service state changed by the job.
- Enable the timer after a manual backup and isolated restore pass. Use only verified snapshots for recovery and offsite copies. Report observed restore results, missing checks and any pending scheduled run or offsite rotation.
