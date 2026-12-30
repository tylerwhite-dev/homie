# OMV Compose plugin

## Download and install

With the Docker repository enabled in [OMV-Extras](omv-extras.md), open **System → Plugins** and install `openmediavault-compose`. In **Services → Compose → Settings**, configure the Compose Files shared folder on NVMe and use the plugin's Docker installation action if Engine is missing. Keep Docker's image storage and application state on NVMe. Record the paths OMV shows. The [architecture](../architecture.md#data-placement) uses `/srv/compose` and `/srv/appdata` as examples.

## Run and verify

1. In **Services → Compose → Files**, add a project or import its YAML. Set the environment values on the host. Copy any extra configuration files to the project folder and restrict access to files that hold credentials.
2. Run **Check**, **Pull**, then **Up**. For projects that use the external SSD, follow the [storage startup check](storage.md#starting-storage-dependent-projects) before **Up**, including after reboot.
3. Check project status and logs in OMV. Use `sudo docker version`, `sudo docker compose version` and `sudo docker run --rm hello-world` to confirm the engine and CLI work.
4. Use the matching application guide to verify the service itself.

## Preserve a project for recovery

Keep the Compose files, environment template, runtime file locations and tested image versions together. Keep the actual environment file and other credentials in a protected backup. Save a copy of the deployment files outside Homelab so you can recover while Forgejo and OMV are down. Test that a fresh machine can load the project using Docker Compose CLI. See the [Forgejo recovery drill](forgejo/README.md#back-up-and-test-recovery).

[OMV 8 Docker setup](https://wiki.omv-extras.org/doku.php?id=omv8:docker_in_omv) · [Compose plugin manual](https://wiki.omv-extras.org/doku.php?id=omv8:omv8_plugins:docker_compose)
