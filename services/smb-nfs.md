# SMB and NFS shares

## Install and start

Use the built-in SMB/CIFS and NFS services in [OpenMediaVault](openmediavault.md). First provision and verify the [storage mount](storage.md). Create an OMV shared folder such as `documents` for the first test. Keep Nextcloud's private data directory out of SMB and NFS shares.

- For SMB, create an OMV user, grant the intended shared-folder privileges, and ensure the filesystem permissions agree. Under **Services → SMB/CIFS**, enable SMB and add an authenticated share for `documents`. Apply the changes.
- Enable NFS in OMV if a client needs it. Add the share with allowed client IPs or the actual trusted LAN subnet, starting read-only. Keep root squashing and verify the user and group IDs for writes before switching a production export to read/write. Use the actual export path and version from OMV.

## Verify

From Explorer use `\\homelab.local\documents`. From macOS Finder use `smb://homelab.local/documents`. Sign in as a user with write access, then create and read a test file. Check that a read-only user can't write and that a user without access can't open the share.

On a Debian NFS client, install `nfs-common` and mount using `sudo mount -t nfs homelab.local:/EXPORT_PATH /mnt/nas-test` after creating the temporary mount point. Verify directory listing and the intended access, then run `sudo umount /mnt/nas-test`. Use the IP to isolate mDNS issues if necessary.

[OpenMediaVault services documentation](https://docs.openmediavault.org/en/stable/administration/services/index.html)
