# OMV-Extras

## Download and install

On a supported [OMV](openmediavault.md) release, run `dpkg-query -W openmediavault-omvextrasorg` to check for OMV-Extras. If the package is missing, download and read the installer from the [OMV-Extras project](https://wiki.omv-extras.org/doku.php?id=misc_docs:omv_extras) before running it.

```sh
wget -O omv-extras-install https://github.com/OpenMediaVault-Plugin-Developers/packages/raw/master/install
less omv-extras-install
sudo bash omv-extras-install
```

## Configure and verify

Refresh the OMV web interface. Confirm **System → OMV-Extras** is available and the package query reports an installed version. Enable the **Docker repo** there and apply before installing the [Compose plugin](openmediavault-compose.md). Check that the mergerfs plugin for your OMV release appears under **System → Plugins**.
