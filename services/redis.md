# Redis for Nextcloud

## Download and start

The [Nextcloud Compose project](nextcloud/README.md) pulls the [official Redis image](https://hub.docker.com/_/redis) and starts Redis on the private backend network. Nextcloud uses Redis for caching and transactional file locking. Redis stores its data on NVMe and relies on the backend network for isolation. Leave port 6379 unpublished and limit that network to the Nextcloud stack.

## Verify

From the Nextcloud project directory run:

```sh
sudo docker compose exec redis redis-cli ping
sudo docker compose exec --user www-data app php occ config:system:get memcache.locking
```

Expect `PONG` and `\OC\Memcache\Redis` after Nextcloud has finished installation. Upload a test file and watch the Nextcloud logs for connection or locking errors.
