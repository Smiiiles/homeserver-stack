# homeserver-stack

The Docker Compose setup of a single home server running Fedora Server: media, photos, music, DNS, monitoring and a reverse proxy. Everything is in one main compose file, plus a few small projects in their own folders.

Written with Claude Opus 5.5 (Medium).

## What's in it

| Area | Services |
| --- | --- |
| Media | Jellyfin, Seerr, JFA-Go, list-sync |
| Library management | Sonarr, Radarr, Bazarr, Prowlarr, Recyclarr, Tdarr |
| Downloads | qBittorrent, autobrr, cross-seed, FlareSolverr, Cleanuparr |
| Music (profile `music`) | Lidarr, Navidrome, slskd, Aurral |
| Photos | Immich |
| VPN | gluetun, with the download clients and indexers in its network namespace |
| DNS | Pi-hole, unbound (DNS over TLS to Quad9) |
| Proxy | Caddy |
| Monitoring and dashboards | Uptime Kuma, Scrutiny, Dashdot, Homarr |
| Updates | Watchtower |

Separate projects: `paperless/` (Paperless-ngx), `searxng/` (SearXNG), `changedetection/` (changedetection.io), `tracker-tracker/`.

## Layout

The compose file assumes these mounts on the host. Change them to your own disks:

| Host path | Used for |
| --- | --- |
| `/mnt/1tbhdd` | downloads, music, photos, backups, Tdarr cache |
| `/mnt/4tbhdd` | main media library and downloads (same disk, so hardlinks work) |
| `/mnt/ssd`, `/mnt/nvme` | faster media folders, Jellyfin transcodes |

Most services use host networking. The ones behind the VPN use `network_mode: service:gluetun`, so their web UIs are published on gluetun's ports: qBittorrent 8090, Prowlarr 9696, FlareSolverr 8191, autobrr 7474, slskd 5030, cross-seed 2468.

## Setup

```bash
cp .env.example .env
```

```bash
cp immich.env.example immich.env
```

```bash
cp gluetun/gluetun.env.example gluetun/gluetun.env
```

```bash
mkdir -p caddy/config && cp caddy/Caddyfile.example caddy/config/Caddyfile
```

Fill in the values, then:

```bash
docker compose up -d
```

The music stack is off by default:

```bash
docker compose --profile music up -d
```

The separate projects each have their own `.env.example`. Copy it to `.env` in the same folder and run `docker compose up -d` there.

### tracker-tracker

Built from [rednato25/tracker-tracker](https://github.com/rednato25/tracker-tracker):

```bash
git clone https://github.com/rednato25/tracker-tracker tracker-tracker/src && docker build -t tracker-tracker:local tracker-tracker/src
```

## Notes

- **gluetun**: `gluetun/iptables/post-rules.txt` blocks IPv6 web traffic inside the VPN namespace, so nothing leaks over IPv6 if the provider's IPv6 is flaky.
- **unbound**: runs on a small internal network (`172.30.53.0/29`, fixed IP `172.30.53.3`). Set Pi-hole's upstream DNS to `172.30.53.3#53`.
- **Caddy**: `HOST_IP` is passed into the container, so the Caddyfile can use `{$HOST_IP}`. The SearXNG block shows a login that sets a long-lived cookie, so you only log in once per browser. Generate the hash with `caddy hash-password`.
- **Watchtower** updates everything at 04:00 except containers labeled `com.centurylinklabs.watchtower.enable=false` (gluetun, qBittorrent, Lidarr, Uptime Kuma, Caddy). Jellyfin gets a config backup tarball before each update.
- **Scrutiny** has the disk devices hardcoded (`/dev/sda` and so on). Change them to match your machine.
- **Tdarr** needs `/dev/dri` and the `render` group's GID in `group_add` for VAAPI.

## License

MIT, see `LICENSE`.
