# Nextcloud as a Google Workspace replacement

Start with [Nextcloud](nextcloud/README.md) and working [HTTPS](nextcloud-https.md). Use a regular test account and a small set of files, events, contacts and photos before moving primary accounts.

## Drive and Photos

1. Open **Files** in the web interface and create a test folder. Install the [official desktop client](https://nextcloud.com/install/#install-clients) on macOS, Windows and Linux. Connect to `https://cloud.local/` and select a local test directory for synchronisation.
2. Install the official Nextcloud app on Android and iOS. Sign in, open a synced file, and test uploading a file back. Grant photo access and configure camera upload to a folder such as `Photos/Camera/PHONE_NAME`. On iOS, allow local network access if requested.
3. In the server's **Apps** screen confirm **Photos** is enabled, then open it to view the uploaded images. Take a photo on each phone and check that it uploads. Repeat with the app in the background and after leaving and rejoining home Wi-Fi. Record when the uploads worked.
4. For a pilot migration, download a sample of Google Drive files and export any native Google documents into usable formats. Upload that sample and compare folder structure and file contents. For Google Photos, export a small sample and verify capture dates and duplicates in Photos before importing the full archive. If the photo trial shows you need a feature that Nextcloud Photos lacks, use the [Immich pilot](immich/README.md) to compare the same photo sample before choosing one camera uploader for each phone.

## Calendar and Contacts

1. In Nextcloud **Apps**, install and enable **Calendar** and **Contacts**. Create a test calendar and address book. Import a sample `.ics` in Calendar and a sample `.vcf` in Contacts.
2. In the user's security settings, create a separate app password for each DAV client. If the client accepts a base URL, enter `https://cloud.local/remote.php/dav`. If Apple account setup needs a principal URL, use `https://cloud.local/remote.php/dav/principals/users/USERNAME/`.
3. On macOS, add separate CalDAV and CardDAV accounts in **Internet Accounts**. On iOS, add them via the Calendar and Contacts account settings. On Android, install **DAVx⁵**, add the Nextcloud account by URL and app password, and select the calendar and address book to sync. On Windows and Linux, start with the web interface for Calendar and Contacts.
4. To check discovery, run `curl -I https://cloud.local/.well-known/caldav` and repeat for `carddav`. Expect a redirect toward the Nextcloud DAV endpoint. If discovery fails, test the explicit URL and troubleshoot the redirect using the upstream guide.

## Verify before migration

Create, edit and delete a disposable event and contact on a device and confirm the changes in Nextcloud and on a second device. Check time zones, recurring events and contact fields. Check which account receives newly created entries. Keep the Google accounts and original exports available until you have verified the imported data and can restore the Nextcloud instance and files from a separate backup.

[Nextcloud user manual](https://docs.nextcloud.com/server/stable/user_manual/en/) · [macOS](https://docs.nextcloud.com/server/stable/user_manual/en/groupware/sync_osx.html) · [iOS](https://docs.nextcloud.com/server/stable/user_manual/en/groupware/sync_ios.html) · [Android](https://docs.nextcloud.com/server/stable/user_manual/en/groupware/sync_android.html) · [DAV discovery troubleshooting](https://docs.nextcloud.com/server/stable/admin_manual/issues/general_troubleshooting.html)
