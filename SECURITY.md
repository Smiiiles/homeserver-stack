# Security policy

## Supported versions

Only the latest release gets fixes.

## Scope

This covers the Docker Compose files, service configs, network and VPN routing setup and scripts in this repository, especially VPN leaks, exposed ports and secret handling.

Report vulnerabilities in upstream container images or applications (Jellyfin, Immich, Caddy, gluetun, Pi-hole, unbound, qBittorrent, qui, the *arrs, etc.) to those projects instead, unless the issue comes from the configuration here.

## Verifying releases

No binaries are shipped. Release archives built by the workflow include GitHub build provenance attestations and a `SHA256SUMS` file.

- **Attestation:** `gh attestation verify <file> -R Smiiiles/homeserver-stack`
- **Checksum:** compare the file's SHA-256 hash against `SHA256SUMS` on the release page

## Reporting a vulnerability

Please don't open a public issue. Use one of these instead:

- **GitHub:** open the Security tab and click Report a vulnerability. This creates a private advisory that only you and I can see.
- **Email:** smiles.foil072@passinbox.com

Include what's affected, how to reproduce it and what an attacker could do with it. Confirmed issues get fixed in a new release, and you get credited in the advisory unless you'd rather stay anonymous.
