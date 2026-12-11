# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `qui` (`ghcr.io/autobrr/qui:latest`, port `7476`) on both the main server and `laptopserver/`, with matching qBittorrent download mounts for Local Filesystem Access and Copy groups.

### Changed

- Uptime Kuma moved to the v2 tag, with notes on migrating from v1.

## [1.1.0] - 2026-11-30

### Added

- `laptopserver/`: a second server with Pi-hole and unbound DNS, a minimal VPN-only qBittorrent with Prowlarr, cross-seed and Cleanuparr, plus Uptime Kuma v2, Scrutiny, Dashdot and Homarr.
- `docs/`: firewall and fail2ban, VPN, Cleanuparr and monitoring.

## [1.0.0] - 2026-11-30

### Added

- First tagged version of my Docker Compose stack.

[unreleased]: https://github.com/Smiiiles/homeserver-stack/compare/v1.1.0...HEAD
[1.1.0]: https://github.com/Smiiiles/homeserver-stack/compare/v1.0.0...v1.1.0
[1.0.0]: https://github.com/Smiiiles/homeserver-stack/releases/tag/v1.0.0
