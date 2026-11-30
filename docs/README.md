# Docs

Notes on how the two servers are set up and why. The main server is the root of this repo; the second box is in [laptopserver/](../laptopserver/).

| Doc | What it covers |
| --- | --- |
| [firewall-and-fail2ban.md](firewall-and-fail2ban.md) | firewalld vs ufw, how Docker bypasses the firewall, fail2ban jails |
| [vpn.md](vpn.md) | gluetun with AirVPN, port forwarding, the guard and failover scripts |
| [cleanuparr.md](cleanuparr.md) | How seeding cleanup is set up with Cleanuparr |
| [monitoring.md](monitoring.md) | Uptime Kuma on both servers, watching each other, disk alerts, mail |
