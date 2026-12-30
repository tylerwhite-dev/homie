# Agent deployment guide

Use the [architecture](../../architecture.md) for deployment scope and the [service guides](../../README.md#deployment-guides) for installation details. These instructions describe the first LAN deployment. They have not been tested end to end on the target nodes.

## Deployment order

| Step | Check before moving on |
|---|---|
| 1. Confirm what to deploy | If the requested services are unclear, ask the user. Record which services and nodes are in scope and inspect their current state. Copy the [inventory template](inventory.example.yaml) outside the repository. |
| 2. [Prepare the selected hosts](bootstrap.md) | Confirm host identity, SSH key access and sudo. Where Docker is needed, verify Docker and Compose work. Confirm intended ports are available or already used by the expected service. |
| 3. Prepare the prerequisites that each service needs | For SSD-backed services, verify the exact mountpoint, UUID and permissions. For proxied services, check the shared network and first Traefik route. For HTTPS, confirm the matching certificate and client trust. |
| 4. [Start the selected services](projects.md) | Verify the Compose files and environment, use the existing project identity when resuming, and confirm any required database and cache are ready. Start one project at a time and verify it responds before starting anything that relies on it. |
| 5. [Verify the deployment](acceptance.md) | Test each requested service from the server and the relevant LAN client. Enable monitors after their targets pass. Record which client and recovery checks are still pending. |

Run independent work when its own checks pass. Infra can run Pi-hole and Kuma while Homelab is being prepared. RustDesk can start once its Docker host, local storage and ports are ready. If a prerequisite fails, pause only the work that depends on it.

When backups are in scope, follow the [backup agent rules](../../backup/AGENTS.md) and [deployment guide](../../backup/deployment.md).

## What the agent can do

- With confirmed SSH and sudo access, inspect both nodes, install approved packages, stage Compose projects, and run server-side checks. Use an authorized LAN browser session for OMV and application setup screens.
- Discover addresses, interfaces, mountpoints, versions and existing project paths from the actual systems. Ask the user for decisions that cannot be observed, such as a DNS provider, notification channel or intended client devices, only when needed by the selected services. Keep passwords, private keys and tokens in approved local storage.
- Check the existing services, files, volumes and mounts before changing them. For an existing installation, verify access and current settings before applying first-run steps. Keep service data in place when retrying.
- Pause the affected step if the target disk is unknown, the mounted device is wrong, a required port is taken by an unexpected process, or existing state disagrees with the inventory. Report the evidence and continue independent work.
- Ask for operator action when you need physical media, a local console, a router sign-in, or a client device you cannot access. Obtain approval before formatting, changing DNS for the whole LAN, running outage tests, or modifying existing production accounts or data when the deployment authorization does not cover that action.

For each project record the node, real configuration path, project name, selected image tags, data locations, service URLs and acceptance results. Use **passed**, **failed**, **blocked**, **pending**, or **not requested** for each check. Mark a check blocked when a prerequisite is missing and pending when the check is scheduled for later. Capture a sanitized error or expected output with failures.
