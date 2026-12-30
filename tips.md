# Example requests for the deployment agent

Start with the [setup checklist](setup-checklist.md) and pick a request below. Replace the `<placeholders>` with your local details. The agent can discover interfaces, mount points, UUIDs and current service versions after it has access. Give it the path to your completed [service inventory](services/agent-deployment/inventory.example.yaml) and [backup inventory](backup/inventory.example.yaml) if you have them. Keep credentials in protected storage and share access or a reference when needed.

## Inspect an existing setup

```text
Read setup-checklist.md and services/agent-deployment/README.md. Inspect Homelab at <SSH target> and Infra at <SSH target> without making changes. Identify what already runs, where its data lives, which disks are mounted, and what is missing for <services I want>. Fill in the verified details in my local inventory at <path>. Give me the deployment order and ask only for decisions or access you still need from me.
```

## Deploy the base infrastructure

```text
Follow the repository deployment guide and setup checklist. On Homelab, deploy or complete OMV, Docker Compose, Avahi, docker-mdns and Traefik. On Infra, deploy Pi-hole and Uptime Kuma. Both hosts are reachable at <SSH targets>. Use the existing system disks and <approved data disk>. Reuse working components. Verify OMV by IP and through nas.local, confirm Pi-hole works on <test client>, and test Kuma notifications. Keep router-wide DNS changes outside this run.
```

## Add applications to a running Homelab

```text
Deploy Forgejo and Nextcloud on the existing Homelab using their service guides. Include their required databases, Nextcloud Redis and cron, and both Traefik routes. Use <existing data disk> and preserve any existing databases and appdata. Use <local CA location or access reference> for cloud.local. Verify Forgejo by cloning and pushing to a disposable repository. Verify Nextcloud over HTTPS with a test file and report any phone or desktop trust checks I need to perform.
```

## Commission storage before moving primary data

```text
Prepare the previously selected application disk <disk identifier> using the storage guide. Account for the data already on it before changing mounts or permissions. Set up <SMB, NFS, or both> for <shared folders and intended clients>. Test read and write permissions with disposable files and confirm storage-dependent projects refuse to start against a missing test mount. Keep primary data migration out of this run.
```

## Deploy and test backups

```text
Read backup/AGENTS.md and follow backup/deployment.md using my local backup inventory at <path>. Configure nightly backups for <selected services and folders> to <USB disk or SFTP repository>. Application pauses are authorized during <maintenance window and time zone>. Test a small file restore first, then restore <first application> into <isolated test target>. Enable the nightly timer after the manual checks pass and verify Kuma receives the success heartbeat. If the offline disk <disk identifier> is available, copy the verified snapshots and restore a sample from that disk. Report the first scheduled run and offsite rotation as pending until they have happened.
```

## Resume an interrupted deployment

```text
Continue deploying <remaining services> using the setup checklist and the last deployment report at <path>. Inspect the live hosts before applying changes. Preserve working projects and their data. If a missing mount, port conflict or permission issue blocks one service, record the blocker and proceed with independent services in scope. Mark each acceptance check with its observed result and tell me what still requires my action.
```

## Rehearse a Homelab replacement

```text
Use the backup recovery guide to restore <selected services> on <spare host or isolated VM>. Retrieve the backup without relying on the original Forgejo or OMV instance. Keep the restored projects isolated from production clients. Verify the application checks in the setup checklist and record how long recovery took, which backup points you used, and which host settings had to be recreated manually.
```
