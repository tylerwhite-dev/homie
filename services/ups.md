# UPS for Homelab, DAS, and Infra

See the [backup power diagram](../architecture.md#backup-power-planned) for the wiring. The plan still needs a UPS and DAS selection, driver tests and shutdown timing checks.

## What to check before buying

| Requirement | What to verify for the exact SKU |
|---|---|
| Electrical compatibility | Match local mains voltage, frequency, grounding, and outlet type. Check that the supplied cables fit each power supply and that at least three outlets are battery-backed. |
| Load rating | Measure the combined AC load of Homelab, the DAS with its intended drives, and Infra. Include server load and simultaneous disk spin-up. Check both the UPS watt and VA limits and the current limit of each outlet group. As a starting point, keep the measured sustained load at or below about 75 to 80% of each applicable rating. Check startup peaks separately. |
| Runtime | Look up the manufacturer's runtime curve at the measured load in watts. Bench-test the usable time from the first reading below 50% to the UPS cutoff. Budget for detection, service stop, unmounts, host shutdown, and the programmed outlet delay, with margin for battery aging and higher load. Use the measured runtime to check the time budget. |
| Transfer and waveform | Check the UPS transfer time and the power supplies' requirements on battery. Prefer a pure sine wave model when required by the server PSU or when its active-PFC compatibility is uncertain. Check that the DAS and Infra stay up through both transfer directions. |
| USB telemetry | Look up the exact model and driver in the NUT compatibility list and the Devices Dumps Library. Confirm that the driver in the target Debian release reports `ups.status` and numeric `battery.charge` on battery and on mains. `battery.runtime` is helpful for logging and testing. |
| Selective power control | Look for a battery-backed switched group for Homelab and DAS plus a battery-backed outlet outside that group for Infra. Confirm that the UPS, firmware, and NUT driver can target that group, apply an off delay, and restore it automatically on stable mains. Ask for the exact model's manual and a driver command list. Verify outlet control separately from USB monitoring and driver compatibility. |
| Recovery and maintenance | Check what happens when mains returns during the shutdown delay, when the battery is depleted, and when power flickers. Check any minimum recharge requirement, the DAS behavior after AC returns, and the availability of replacement batteries. |

[Eaton UPS sizing guide](https://www.eaton.com/us/en-us/products/backup-power-ups-surge-it-power-distribution/backup-power-ups/ups-sizing-guide.html) · [NUT Hardware Compatibility List and device dumps](https://networkupstools.org/stable-hcl.html)

## Connect the equipment

1. Connect the UPS input as directed by its installation manual and charge the battery before commissioning. Use the manufacturer-approved power cords and distribution accessories.
2. Connect Homelab and the DAS power supplies to the same battery-backed switched group. Connect Infra's power supply to a battery-backed outlet outside that group. Label the outlets and record the hardware group number. Keep within the group current limit.
3. Keep the DAS storage USB cable connected directly to Homelab. Run a separate USB data cable from the UPS management port to Homelab. This keeps the shutdown path available when the router or the LAN goes down.
4. Set the DAS to start when AC returns if the enclosure supports it. For unattended restart, check the server firmware's **Power On after AC loss** setting. The DAS and Homelab receive power at the same time. Make services wait for their storage mounts before they start.

## Configure NUT on Debian

Use the Debian host packages. If an OMV plugin manages NUT on this host, set the equivalent options through the plugin and check the resulting files after OMV applies changes.

```sh
sudo apt install nut-server nut-client
```

In `/etc/nut/nut.conf`, set `MODE=standalone`. In `/etc/nut/ups.conf`, define the device using the driver from the compatibility list. This example assumes USB HID. The `sdorder` setting excludes the device from the generic `upsdrvctl shutdown` sequence while outlet control is being validated. Keep this setting until you've tested how to shut off the selected outlet group.

```ini
[homelab-ups]
    driver = usbhid-ups
    port = auto
    sdorder = -1
```

In `/etc/nut/upsd.conf`, set `LISTEN 127.0.0.1 3493` for local-only monitoring. Add a dedicated monitoring account to `/etc/nut/upsd.users`.

```ini
[homelab-monitor]
    password = REPLACE_WITH_LOCAL_PASSWORD
    upsmon primary
```

In `/etc/nut/upsmon.conf`, set the following values. Replace the placeholder on the host and restrict access to both credential-bearing files using the Debian package's ownership and permissions. Use the shutdown flag path already configured by the distribution and verify that the late shutdown integration reads the same path.

```text
MONITOR homelab-ups@127.0.0.1 1 homelab-monitor REPLACE_WITH_LOCAL_PASSWORD primary
MINSUPPLIES 1
SHUTDOWNCMD "/sbin/shutdown -h +0"
```

Find the unit names installed by the package. Apply the driver, server and monitor configuration in that order. Check the output of the commands below before enabling automatic power-off.

```sh
systemctl list-unit-files 'nut*'
upsc homelab-ups@127.0.0.1
upscmd -l homelab-ups@127.0.0.1
upsrw homelab-ups@127.0.0.1
```

Record the reported charge and status on mains and during a brief, controlled input-power failure. Match `OB` as a token because the status may contain several flags. Use the command and variable lists to find the outlet control. Test that the selected command switches the outlet group you mapped.

[NUT configuration notes](https://networkupstools.org/docs/user-manual.chunked/Configuration_notes.html) · [Debian upsmon.conf manual](https://manpages.debian.org/trixie/nut-client/upsmon.conf.5.en.html) · [NUT upscmd manual](https://networkupstools.org/docs/man/upscmd.html)

## Configure the 50% trigger and shutdown order

- Run a local, non-overlapping systemd timer on Homelab. Start with a five-second interval and account for the driver's own telemetry refresh rate in the runtime test. Each run should call `upsc homelab-ups@127.0.0.1` once with a timeout and parse `ups.status` and `battery.charge` from that response. Require a successful query, an `OB` token, no `OL` token, and a valid numeric charge in the range from 0 to less than 50. Log missing, invalid, or stale data and skip the custom trigger on that poll.
- Keep the check in log-only mode during setup and testing. Once you enable shutdown, recheck both values immediately before issuing `upsmon -c fsd`. Issue it once per shutdown sequence. A successful trigger should suppress repeated requests until reboot. Log failed requests and retries. Keep native NUT low-battery handling as an emergency fallback. It can initiate shutdown independently of the 50% rule, including if communication is lost after the UPS was last seen on battery.
- Use the same service and mount order for the custom trigger and native NUT shutdown. List the Compose projects, Docker bind mounts, SMB/NFS exports and mount units generated by OMV that use the DAS. Order the workload units after the storage mount units so that systemd stops workloads before mounts. Make the mergerfs mount depend on its underlying ext4 mounts so shutdown unmounts the pool first. Give services enough stop time to finish writes. After reboot, start each storage-dependent Compose project only when its required filesystems are mounted. This keeps it from writing into an empty mount directory if a disk is missing.
- Run the selective outlet action only in the late shutdown path and only for a UPS-triggered shutdown. Test that the shutdown path confirms a clean unmount before sending the outlet command. If an unmount fails or the expected success signal is missing, skip the outlet command and let Debian continue its normal shutdown path. Never make a failed unmount trigger immediate power removal.
- Use the hardware and driver manuals to identify the outlet group command and its delay settings. On versions supporting `sdcommands`, a driver-supported group-specific shutdown command can be integrated with `upsdrvctl shutdown` after confirming the driver accepts it in shutdown mode. Remove `sdorder = -1` only after testing the group command and the check for clean unmounts. Include any Debian package hook that runs automatically in those tests. If this path is unavailable, the selected hardware needs a documented group-specific late shutdown mechanism before automatic outlet power-off can be enabled. An `upscmd`-based implementation needs the driver and `upsd` running when it sends the command. Keep those dependencies alive until it completes.
- Use a UPS-side off delay longer than the verified time from issuing the command to the host finishing shutdown. Configure the group's restart behavior to finish the off/on cycle even if mains returns during shutdown, with enough time off for the server to detect AC loss. Keep Infra's outlet outside that cycle. Infra's own low-battery policy remains a separate deployment decision.

[NUT ups.conf manual](https://networkupstools.org/docs/man/ups.conf.html) · [NUT upsmon manual](https://networkupstools.org/docs/man/upsmon.html)

## Commission and verify

1. Test outlet mapping and restore behavior with test loads before using commands that can cut the real equipment's power. Simulate an outage using the manufacturer's approved method. Verify that only the target group cycles.
2. Exercise the charge rule in log-only mode with test readings. Check mains at 49%, battery at 50%, battery at 49%, invalid or stale telemetry, brief outages, and mains returning before the shutdown is committed.
3. Schedule a maintenance window and test the full sequence with the DAS mounted. Record time to stop services, unmount the pool and disks, halt the host, and remove outlet power. Check that Infra stays powered. Run this test under a load that matches normal use and verify that the remaining battery runtime meets the margin you planned.
4. Test mains returning during shutdown and after the group is already off. Confirm the group restarts, disks appear, the expected filesystems mount, and dependent services start afterwards. Inspect the previous boot's journal and check the filesystem and service logs for errors.
5. Test the failure path with outlet switching disabled to confirm that an unmount failure prevents the selective outlet command. Record the tested hardware revision, driver, command, group mapping, measured peak load, and observed delays in your local commissioning notes before enabling automatic outlet switching for regular use.
