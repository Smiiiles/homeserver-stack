# VPN

Torrent traffic on both servers goes through [gluetun](https://github.com/qdm12/gluetun) with AirVPN over WireGuard. The torrent client, indexers and cross-seed use `network_mode: service:gluetun`, so they share its network namespace and have no route out except the tunnel.

## One VPN device per server

Each server has its own AirVPN device (its own WireGuard key) and its own forwarded port. Two places using the same key at the same time keep knocking each other off. The forwarded port has to match qBittorrent's listening port exactly; don't remap it to a different local port.

AirVPN's "anti-geolocation" DNS option is set per device and can be on for new devices. Turn it off (Client Area > Devices > DNS > "Not active / neutral"). With it on, some Cloudflare-hosted sites see a different exit IP where the forwarded port doesn't work, and trackers behind Cloudflare mark you as not connectable.

## Pinned images

gluetun and qBittorrent are pinned by digest and excluded from Watchtower. They are updated by hand after checking the release.

## Scripts

From [homeserver-tools](https://github.com/Smiiiles/homeserver-tools):

| Script | Runs | What it does |
| --- | --- | --- |
| `gluetun-deps-guard.py` | systemd timer, every 30 s | Recreates containers left on a dead network namespace after gluetun restarts |
| `gluetun-failover.py` | cron, every minute | Pins one server and switches to another when the exit stops working. Also checks hourly that Cloudflare sees the same exit IP |
| `gluetun-flap-alert.py` | cron, every 5 min | Mails when gluetun keeps restarting |
| `airvpn-status` | by hand | Lists a country's AirVPN servers by load |

Check the current exit:

```bash
docker exec gluetun wget -qO- https://airvpn.org/api/whatismyip/
```
