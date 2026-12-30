# Homepage dashboard

## Download and start

For the optional dashboard, use [Homepage's official container](https://gethomepage.dev/installation/docker/). In [OMV Compose](../openmediavault-compose.md), set `APPDATA` to the real NVMe path and create the `homepage` configuration directory. Keep the dashboard limited to the home LAN.

Copy [compose.yaml](compose.yaml) and [example.env](example.env) into the OMV Compose project directory. Save the filled template as the project's local `.env`.

Copy [services.yaml](services.yaml) into the Homepage configuration directory, keep the entries for your deployed services and start the project.

## Verify

Open `http://home.local/` from a LAN browser and click each configured link. If the dashboard reports an invalid host, compare the URL and received Host header with `HOMEPAGE_ALLOWED_HOSTS`.

[Homepage services configuration](https://gethomepage.dev/configs/services/)
