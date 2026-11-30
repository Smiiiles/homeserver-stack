# Cleanuparr

[Cleanuparr](https://github.com/Cleanuparr/Cleanuparr) removes torrents once they've seeded enough. qBittorrent's own share limits are turned off (`GlobalMaxRatio=-1`, `GlobalMaxSeedingMinutes=-1`), so Cleanuparr's Download Cleaner is the only thing that deletes.

## Rules

Rules are per category and per tracker, and private trackers are matched by their announce host:

- **Public torrents**: deleted at ratio 6, or after a maximum seed time, with a minimum seed time first.
- **Private torrents**: one rule per tracker. The minimum seed time is that tracker's requirement plus a small buffer, never lower than the public rule. The maximum ratio can be lower than the public one.
- **Cross-seeds**: time-based only, since ratio on a cross-seed says little.
- **`keep` category**: never touched. It's in Cleanuparr's global ignore list.

## On the second server

The second server copies the main server's rules but has no *arr apps, so:

- Its Cleanuparr has no Sonarr, Radarr or Lidarr connections.
- Queue Cleaner, Malware Blocker and Seeker are off. They only work through the *arr apps.
- Rules only use the `manual`, `manual.cross-seed` and `cross-seed-link` categories.

Copying the main server's Cleanuparr config without removing the *arr connections would make the second server clean the main server's queues too.
