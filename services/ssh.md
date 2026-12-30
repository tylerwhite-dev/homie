# SSH on Homelab and Infra

## Install and start

On Debian or Raspberry Pi OS, use the SSH option during OS installation or install the packaged server locally.

```sh
sudo apt update
sudo apt install openssh-server
sudo systemctl enable --now ssh
```

On OMV, manage the setting under **Services → SSH** and add the administrator to the SSH access group for that OMV release. Check the account again after OMV installation. From a client with OpenSSH, use `ssh USER@HOST_IP`. After [Avahi](avahi.md), use `ssh USER@homelab.local` or `ssh USER@infra.local`. Compare the first-connection fingerprint with the host console before accepting it.

Generate a client key with `ssh-keygen -t ed25519` and install only its public part in the host user's `~/.ssh/authorized_keys`. Keep the current session open while testing a second login with the key. Disable password authentication through the host's supported configuration after confirming key access and console recovery.

## Verify

On the host, run `systemctl is-active ssh` and `sudo /usr/sbin/sshd -t`. From the client, sign in and run `hostname -s` and `id` to check the host and account. Keep SSH available on the LAN without router port forwarding.

[Debian OpenSSH server manual](https://manpages.debian.org/trixie/openssh-server/sshd.8.en.html)
