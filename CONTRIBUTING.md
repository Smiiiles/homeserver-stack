# Contributing

Thanks for wanting to help. Bug reports, ideas and pull requests are all welcome.

## Reporting a bug

Open an [issue](https://github.com/Smiiiles/homeserver-stack/issues). Describe what you did, what you expected and what happened instead. Also say which service, your distro and Docker version, and include `docker compose logs` for that service. Leave out paths, IPs, keys or anything else you don't want public.

## Making a change

1. Fork the repo and branch off `main`.
2. Validate the compose file and start only the services you changed:

   ~~~
   docker compose config -q
   docker compose up -d <service>
   ~~~

3. If the service should run behind gluetun, check that it still does. This should print `container:` followed by gluetun's ID:

   ~~~
   docker inspect -f '{{.HostConfig.NetworkMode}}' <service>
   ~~~

4. If users will notice the change, add a line under `[Unreleased]` in [CHANGELOG.md](CHANGELOG.md).
5. Open a pull request that says what changed and how you tested it.

Open an issue first for bigger changes or new features, so we can agree on the approach before you spend time on it.

## Be careful with

These can expose a server or leak your IP:

- ports opened to the internet, and reverse proxy routes in the Caddyfile
- anything that takes a container off gluetun's network, so its traffic leaves without the VPN
- passwords and keys. They go in `.env` files, never in the repo
- volumes, and anything that can delete data

Say in the pull request if your change touches any of these, and why.

## License

By contributing, you agree that your contributions are licensed under the MIT License, the same as the rest of the project.

If you contribute code or text you didn't write, say where it's from and make sure its license allows it.
