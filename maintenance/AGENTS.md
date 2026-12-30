# Maintenance agent rules

Use the [maintenance guide](README.md) for troubleshooting, upgrades and rollback.

- Start with read-only checks on the affected host. Verify mount identity and the existing Compose project before changing service state. Keep diagnostics read-only and keep secret values out of output.
- Perform restarts, upgrades and other disruptive tests only within the authorized scope and maintenance window. Use the existing service management workflow.
- Check the recovery point and version compatibility before updating. Verify the affected service after a change or rollback and report what passed and what is pending.
