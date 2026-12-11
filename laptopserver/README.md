# LaptopServer

An old laptop (Lenovo IdeaPad 3, i3-1215U, 8 GB RAM, 256 GB NVMe) running Fedora Server with the lid closed. It sits at a second location, away from the main server, and does two jobs:

1. **DNS for that network.** Pi-hole with unbound, the same chain as the main server: Pi-hole -> unbound -> DNS over TLS to Quad9.
2. **A small, private torrent client.** One qBittorrent behind a VPN, with qui as the web UI, Prowlarr and cross-seed for cross-seeding, and Cleanuparr for seeding rules. No Sonarr, Radarr or other *arr apps. Torrents are added by hand in the web UI and live on the internal disk, so storage is kept small on purpose.

Everything else is there to keep those two jobs healthy: monitoring, dashboards, update and backup jobs, fail2ban and a firewall.

## What's in it

| Area | Services |
| --- | --- |
| DNS | Pi-hole, unbound |
| Torrents | qBittorrent, qui, Prowlarr, cross-seed, Cleanuparr |
| VPN | gluetun (AirVPN over WireGuard). qBittorrent, Prowlarr and cross-seed share its network namespace |
| Monitoring and dashboards | Uptime Kuma (v2), Scrutiny, Dashdot, Homarr |
| Management | Watchtower, Portainer agent (managed from the main server's Portainer) |

Web UIs: Pi-hole 8888, qBittorrent 8090, qui 7476, Prowlarr 9696, cross-seed 2468, Cleanuparr 11011, Uptime Kuma 3002, Dashdot 3003, Scrutiny 8088, Homarr 7575.

## Setup

```bash
cp .env.example .env
```

```bash
cp gluetun/gluetun.env.example gluetun/gluetun.env
```

```bash
mkdir -p qbittorrent/config/qBittorrent && cp qbittorrent/qBittorrent.conf.example qbittorrent/config/qBittorrent/qBittorrent.conf && cp qbittorrent/categories.json qbittorrent/config/qBittorrent/ && cp qbittorrent/default-category.sh qbittorrent/config/
```

Fill in the values (VPN keys, forwarded port, cross-seed API key), then:

```bash
docker compose up -d
```

## qBittorrent

- Bound to gluetun's `tun0`, so nothing leaves outside the VPN. The listening port is the VPN's forwarded port, and gluetun opens it with `FIREWALL_VPN_INPUT_PORTS`.
- Pinned by digest and excluded from Watchtower, so it never updates to a version that private trackers haven't approved.
- Capped at 2 GB RAM with POSIX disk I/O and a smaller send buffer. libtorrent 1.2 can balloon its memory use, and this box also has to keep DNS alive.
- Categories: `manual` for everything added by hand, `keep` for torrents that cleanup must never touch. qBittorrent has no default-category setting, so `default-category.sh` runs on "torrent added" and sets `manual` when no category was picked. Turn it on with:

```bash
docker exec qbittorrent curl -fsS --data-urlencode 'json={"autorun_on_torrent_added_enabled":true,"autorun_on_torrent_added_program":"/config/default-category.sh \"%I\" \"%L\""}' http://localhost:8080/api/v2/app/setPreferences
```

- The web UI is published on host port 8090 while qBittorrent listens on 8080 inside the container. qBittorrent's Host header check rejects that and answers `Unauthorized`, so the check is turned off:

```bash
docker exec qbittorrent curl -fsS --data-urlencode 'json={"web_ui_host_header_validation_enabled":false}' http://localhost:8080/api/v2/app/setPreferences
```

- On completion, qBittorrent calls cross-seed's webhook (`[AutoRun]` in the config), so new downloads get cross-seeded right away.

## qui

- Runs on the default compose bridge on port `7476` with `${TORRENT_DIR}:/downloads` mounted to match qBittorrent, so Local Filesystem Access and Copy groups work.
- Connects to qBittorrent over the compose bridge (`http://gluetun:8080`, or `:8090` if `WEBUI_PORT=8090`) and Prowlarr at `http://<host-ip>:9696`. Runs standalone, not linked to the main server's instance.

## Ethernet and Wi-Fi

The laptop has no Ethernet port, so it runs on Wi-Fi until a USB Ethernet adapter is plugged in. A NetworkManager profile takes the static IP on Ethernet, and a dispatcher script drops Wi-Fi while Ethernet is up and brings it back when the cable is pulled. After a reboot without the cable, Wi-Fi connects as usual.

```bash
sudo nmcli con add type ethernet con-name server-eth ipv4.method manual ipv4.addresses 192.168.1.20/24 ipv4.gateway 192.168.1.1 ipv4.dns "127.0.0.1 9.9.9.9" ipv4.route-metric 50 ipv6.method disabled connection.autoconnect yes connection.autoconnect-priority 10
```

```bash
sudo install -m 755 system/50-eth-wifi-failover /etc/NetworkManager/dispatcher.d/
```

Change `wlp2s0` in the script to your Wi-Fi interface.

## Host setup

- fail2ban with an sshd jail (`system/sshd.local` goes in `/etc/fail2ban/jail.d/`). See [docs/firewall-and-fail2ban.md](../docs/firewall-and-fail2ban.md).
- firewalld ports for the host-networked services: 3002, 3003, 7575 (and the published ones for completeness).
- Tailscale with `--accept-routes`, so it can reach the main server's LAN and its SMB share.
- Scripts from [homeserver-tools](https://github.com/Smiiiles/homeserver-tools): gluetun guards and failover, disk alert, qBittorrent cleanup and stats, cross-seed helpers and a nightly config backup to the main server's share.

More: [docs/](../docs/).
