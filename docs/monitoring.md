# Monitoring

## Uptime Kuma on both servers

Each server runs its own Uptime Kuma and monitors its own services directly. Each one also monitors the other server's Uptime Kuma. If a whole server goes down, its own Kuma goes with it, so the other one is the one that sends the alert. Every service has exactly one monitor; nothing is checked twice.

The second server's monitors: qBittorrent, Prowlarr, cross-seed, Cleanuparr, Pi-hole (a real DNS lookup), unbound (a DNS lookup on its internal IP), Scrutiny, Dashdot, Homarr, the Portainer agent, a disk push monitor and the main server's Uptime Kuma.

`kuma-setup.py` in [homeserver-tools](https://github.com/Smiiiles/homeserver-tools) creates all of that through the API. Create the admin account in the browser first; the script only logs in.

## Use the `:2` tag

The `latest` tag of `louislam/uptime-kuma` still points to v1, which no longer gets fixes. Use `louislam/uptime-kuma:2`. On a fresh v2 install, `UPTIME_KUMA_DB_TYPE=sqlite` skips the page that asks which database to use. Both servers run v2. An existing v1 install migrates its database on the first v2 start; with about 35 monitors and four months of history that took a long while, and Kuma is down until it finishes. Back up the data folder first and don't stop the container mid-migration.

## Disk alerts

`disk-alert` runs every 5 minutes and pushes disk usage to an Uptime Kuma push monitor. The monitor goes down at 93% and back up below 88%. The push URL is in `/etc/disk-alert.url`.

## Mail

Uptime Kuma and the scripts send mail through the same SMTP login in `/etc/homeserver-tools/smtp.env`. Send a test with:

```bash
sudo /usr/local/bin/gluetun-failover.py --test-mail
```
