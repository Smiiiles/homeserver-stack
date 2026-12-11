<h1 align="center">homeserver-stack</h1>

<p align="center">
  <a href="https://github.com/Smiiiles/homeserver-stack/releases/latest"><img src="https://img.shields.io/github/v/release/Smiiiles/homeserver-stack" alt="Latest release"></a>
  <a href="https://github.com/Smiiiles/homeserver-stack/stargazers"><img src="https://img.shields.io/github/stars/Smiiiles/homeserver-stack" alt="GitHub stars"></a>
  <a href="https://github.com/Smiiiles/homeserver-stack/commits/main"><img src="https://img.shields.io/github/last-commit/Smiiiles/homeserver-stack" alt="Last commit"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Smiiiles/homeserver-stack" alt="License"></a>
  <a href="https://ko-fi.com/smiiles"><img src="https://img.shields.io/badge/Ko--fi-support-FF5E5B?logo=kofi&logoColor=white" alt="Support on Ko-fi"></a>
</p>

The Docker Compose setup of a single home server running Fedora Server: media, photos, music, DNS, monitoring and a reverse proxy. Everything is in one main compose file, plus a few small projects in their own folders.

## What's in it

| Area | Services |
| --- | --- |
| Media | Jellyfin, Seerr, JFA-Go, list-sync |
| Library management | Sonarr, Radarr, Bazarr, Prowlarr, Recyclarr, Tdarr |
| Downloads | qBittorrent, qui, autobrr, cross-seed, FlareSolverr, Cleanuparr |
| Music (profile `music`) | Lidarr, Navidrome, slskd, Aurral |
| Photos | Immich |
| VPN | gluetun, with the download clients and indexers in its network namespace |
| DNS | Pi-hole, unbound (DNS over TLS to Quad9) |
| Proxy | Caddy |
| Monitoring and dashboards | Uptime Kuma, Scrutiny, Dashdot, Homarr |
| Updates | Watchtower |

Separate projects: `paperless/` (Paperless-ngx), `searxng/` (SearXNG), `changedetection/` (changedetection.io), `tracker-tracker/`.

## Second server

[`laptopserver/`](laptopserver/) is a second, much smaller box at another location: DNS for that network (Pi-hole and unbound) plus one minimal, well-configured qBittorrent behind a VPN, with qui, cross-seed and Cleanuparr. No *arr apps. Its README explains the setup.

## Docs

[`docs/`](docs/) has notes on the firewall and fail2ban, the VPN setup, Cleanuparr rules and monitoring, for both servers.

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

- **qui**: runs on the default compose bridge on port `7476` and mounts the same download paths as qBittorrent so Local Filesystem Access and Copy groups (collapsing cross-seeds into one row) work. Connects to qBittorrent at `http://gluetun:8080`, Prowlarr at `http://<host-ip>:9696` (Prowlarr's Kestrel server rejects the `gluetun` hostname), and Sonarr/Radarr on their host ports.
- **gluetun**: `gluetun/iptables/post-rules.txt` blocks IPv6 web traffic inside the VPN namespace, so nothing leaks over IPv6 if the provider's IPv6 is flaky.
- **unbound**: runs on a small internal network (`172.30.53.0/29`, fixed IP `172.30.53.3`). Set Pi-hole's upstream DNS to `172.30.53.3#53`.
- **Caddy**: `HOST_IP` is passed into the container, so the Caddyfile can use `{$HOST_IP}`. The SearXNG block shows a login that sets a long-lived cookie, so you only log in once per browser. Generate the hash with `caddy hash-password`.
- **Watchtower** updates everything at 04:00 except containers labeled `com.centurylinklabs.watchtower.enable=false` (gluetun, qBittorrent, Lidarr, Uptime Kuma, Caddy). Jellyfin gets a config backup tarball before each update.
- **Scrutiny** has the disk devices hardcoded (`/dev/sda` and so on). Change them to match your machine.
- **Tdarr** needs `/dev/dri` and the `render` group's GID in `group_add` for VAAPI.
- Built for my own setup and fixed when I have time. Issues and pull requests are welcome. If something breaks, say which service, your distro and Docker version, and include `docker compose logs` for that service. That helps a lot when trying to reproduce it.

## Contributing

Bug reports, ideas and pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) explains how to get started. Everyone taking part in the project is expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Support

If it's useful to you, starring the repo or buying me a coffee on [Ko-fi](https://ko-fi.com/smiiles) helps keep it going.

Questions, bugs or feature requests: open an [issue](https://github.com/Smiiiles/homeserver-stack/issues), or email [smiles.foil072@passinbox.com](mailto:smiles.foil072@passinbox.com).

## License

MIT, see [LICENSE](LICENSE).

Written with Claude Opus 5.5 (Medium) and Gemini 4 Neon (High).
