# External storage, ext4 and mergerfs

The first deployment uses one SSD in a USB enclosure. Add the multi-disk DAS and mergerfs later. See the [data placement plan](../architecture.md#data-placement) for folder ownership by service.

## Attach and inspect

1. Connect the enclosure to Homelab and identify the SSD by model, serial and size. Run `lsblk -o NAME,TRAN,MODEL,SERIAL,SIZE,FSTYPE,UUID,MOUNTPOINTS` and `sudo journalctl -k -b --no-pager`.
2. If the SSD contains important data, copy it elsewhere and verify the copy before formatting. Use **Storage → File Systems** in [OMV](openmediavault.md) to mount an existing ext4 filesystem or create ext4 only on the confirmed empty target. Record the exact mount point OMV assigns.
3. In **Storage → Shared Folders**, create the folders needed by the first services, including `cloud` for Nextcloud, `sync` for Syncthing, `photos/immich` for Immich, and `media` for Jellyfin. Reserve `cloud` for Nextcloud and configure separate permissions for `sync` and [SMB/NFS](smb-nfs.md) shares. Store Compose files and app state on NVMe.
4. In OMV's SMART interface check whether the USB bridge exposes the SSD. If needed, install `smartmontools` and run `sudo smartctl --scan-open`, then query the identified device using the type reported by the scan. A missing SMART response requires checking the enclosure's passthrough support.

## Starting storage-dependent projects

Set `STORAGE_ROOT` to the actual mount point, for example `/srv/dev-disk-by-uuid-REPLACE_ME`. Before starting [Nextcloud](nextcloud/README.md), [Syncthing](syncthing/README.md), [Immich](immich/README.md) or [Jellyfin](jellyfin/README.md), check the exact mount and its source.

```sh
findmnt --mountpoint "$STORAGE_ROOT" -o TARGET,SOURCE,FSTYPE
```

Confirm the result shows the expected SSD or mergerfs pool and the intended data subdirectory already exists. The storage-dependent containers in these examples have auto-restart off. After a reboot, check the mount again before starting the projects in OMV. Docker won't create a missing source path for these bind mounts. Keep any application subdirectories off the underlying NVMe mount stub. Stop the projects and close SMB and NFS client sessions before unplugging or unmounting the drive. If it disconnects while services are running, check the kernel log, mounts and application state before writing to it again.

## Planned automatic startup

After the manual mount checks pass, give each storage-dependent Compose project a systemd unit. Use the actual mount path assigned by OMV, declare the mount as a startup dependency with `RequiresMountsFor=`, and run a pre-start check that compares the mounted source with the expected SSD UUID or mergerfs pool. Skip startup and log a clear error if the source is missing or different. Use `docker compose up -d` to start the project and `docker compose stop` to stop it before the mount is released. Let systemd own automatic startup for these projects and keep Docker restart policies disabled for their storage-dependent containers.

Test a normal reboot, a boot with the SSD absent, and recovery after mounting the correct SSD and restarting the unit. Also test a controlled disconnect with disposable files. Check SMB and NFS separately so they cannot serve the empty directory under the mount. A mount ordering rule covers startup and clean shutdown. Check runtime I/O errors separately, since a failing USB device can still appear mounted.

[systemd mount dependencies](https://www.freedesktop.org/software/systemd/man/latest/systemd.unit.html#RequiresMountsFor=)

## Later add the DAS and mergerfs

Install `openmediavault-mergerfs` via [OMV-Extras](omv-extras.md). Confirm the DAS exposes individual disks and their unique IDs. Mount each ext4 filesystem separately in OMV, then create a mergerfs pool from the intended branches using the plugin. Verify each branch and the pool with `findmnt`. During a maintenance window, stop writers, copy the existing data and verify it, update application bind mounts and shared folders to the verified pool paths, then test readers and writers. Keep the original data until the migration is verified.

## Verify

Write and read a disposable file on the mounted SSD and check the kernel log for USB resets or I/O errors during a transfer that matches how you'll use the drive. Reboot and confirm OMV mounts the same filesystem. With storage-dependent projects stopped, boot once with the SSD disconnected, confirm the mount check fails and those containers stay stopped, then reconnect and remount before testing service recovery. Store irreplaceable files only after arranging a separate backup.

[OMV 8 mergerfs plugin](https://wiki.omv-extras.org/doku.php?id=omv8:omv8_plugins:mergerfs)
