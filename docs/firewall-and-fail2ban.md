# Firewall and fail2ban

## firewalld, not ufw

Both servers run Fedora Server, which ships firewalld. ufw and firewalld are two front-ends to the same kernel firewall (nftables); you pick one, not both. Both servers use firewalld with the default `FedoraServer` zone. Tailscale's interface sits in the `trusted` zone on the main server.

Check what's open:

```bash
sudo firewall-cmd --list-all
```

Open a port:

```bash
sudo firewall-cmd --permanent --add-port=3002/tcp && sudo firewall-cmd --reload
```

## Docker skips firewalld

Ports published by Docker (`ports:` in compose) are added by Docker's own nftables rules and are reachable even if firewalld doesn't list them. firewalld only matters for services with `network_mode: host` (Uptime Kuma, Dashdot, Homarr, Jellyfin and so on) and for things running directly on the host. The real perimeter is the router: only forward what you want public.

## fail2ban

Install it on Fedora with:

```bash
sudo dnf install -y fail2ban
```

The package pulls in `fail2ban-firewalld`, so bans are added as firewalld rich rules.

Jails in use:

| Jail | Server | What it watches |
| --- | --- | --- |
| `sshd` | both | Failed SSH logins from the systemd journal |
| `caddy-auth` | main | 401 responses in Caddy's access log for sites behind basic auth |

Both use 5 failures in 10 minutes, a 1 hour ban, and `bantime.increment` so repeat offenders get longer bans. The Tailscale range (`100.64.0.0/10`) is in `ignoreip`, so there's always a way back in. The sshd jail is in [laptopserver/system/sshd.local](../laptopserver/system/sshd.local).

Neither server forwards SSH to the internet, so the sshd jail is mostly a safety net. The `caddy-auth` jail is the one that sees real traffic.

Test a jail by failing once on purpose and checking the counter:

```bash
sudo fail2ban-client status caddy-auth
```
