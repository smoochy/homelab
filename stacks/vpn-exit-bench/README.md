# VPN Exit Bench

> Benchmark stack that measures the WireGuard exits the Usenet client's VPN is pinned to, so the allow-list rests on measurements

## Stack Role

This stack directory stores the `compose.yaml`, `README.md`, and tracked `.env.example` for `vpn-exit-bench`.

Benchmarks the Proton WireGuard exits the Usenet client's gluetun is pinned to, so the exit allow-list there rests on measurements rather than on guesses. Each run brings up one short-lived worker container on the selected exit, measures throughput and peer reachability through it, and writes the result to a local SQLite database.

This directory holds `compose.yaml`, `docker-compose.override.yaml`, `README.md` and the tracked `.env.example`. The real `.env` stays local and reaches the host as the encrypted `.env.enc` beside it.

## Services

- `vpn-exit-bench-config-sync` - one-shot init container that reads gluetun's `servers.json` read-only, picks the servers named in `EXIT_NAMES` and writes one wg-quick config per exit into this stack's own appdata
- `vpn-exit-bench-socket-proxy` - restricted Docker API on a stack-private network that carries nothing but the app's own worker lifecycle, so the container-create grant the app needs stays inside this stack
- `vpn-exit-bench` - the web app and the benchmark runner

## Upstream

### `vpn-exit-bench-config-sync`

- Website: [https://github.com/mlo-Tek/VPN-Exit-Bench](https://github.com/mlo-Tek/VPN-Exit-Bench)
- GitHub: [https://github.com/mlo-Tek/VPN-Exit-Bench](https://github.com/mlo-Tek/VPN-Exit-Bench)

### `vpn-exit-bench-socket-proxy`

- Website: [https://hub.docker.com/r/tecnativa/docker-socket-proxy](https://hub.docker.com/r/tecnativa/docker-socket-proxy)
- GitHub: [https://github.com/Tecnativa/docker-socket-proxy](https://github.com/Tecnativa/docker-socket-proxy)

### `vpn-exit-bench`

- Website: [https://github.com/mlo-Tek/VPN-Exit-Bench](https://github.com/mlo-Tek/VPN-Exit-Bench)
- GitHub: [https://github.com/mlo-Tek/VPN-Exit-Bench](https://github.com/mlo-Tek/VPN-Exit-Bench)

## Where the configs come from

This stack has its own exit list: the `EXIT_NAMES` variable in `compose.yaml`, the same Proton server names the Usenet client's gluetun is pinned to in `SERVER_NAMES`. The two lists are kept by hand, so change them together. Endpoint IP and WireGuard public key per server come from gluetun's own `/mnt/user/appdata/gluetun/servers.json`, mounted read-only, and the init container fails with the missing names when a server has left that list.

The private key is the Usenet client tunnel's key (`WG_PRIVATE_KEY` in this stack's encrypted `.env`, the same value as the `GLUETUN_WG_PRIVATE_KEY` that tunnel uses). The tunnel address is Proton's fixed `10.2.0.2/32`. The init container writes `/mnt/user/appdata/vpn-exit-bench/config/vpns/Proton/<name>.conf`, mode 0400, one per exit.

The first directory level under `/config/vpns` is what the app shows as the provider name, hence `Proton`. The files have to be real files on the host rather than a compose `configs:` overlay: for every benchmark the app creates a worker container and bind-mounts the selected config from the host path backing its own `/config`, and a container-local overlay would leave the worker mounting an empty directory.

The init container also deletes a `.conf` it did not write in this run, so a removed exit does not stay on offer as a stale entry.

## Before a benchmark run

Stop the `gluetun` container first (the containers joined to its network go with it), and start it again when the run is done.

A WireGuard key pair may only be live in one tunnel at a time. The server moves the peer to whichever endpoint registered last, so a benchmark on any of these exits takes the Usenet client's tunnel. Every config this stack serves uses that key, so this is not a risk to avoid but a precondition to meet.

## Exposure

Internal router only. The WebUI can create containers through the socket proxy, so it gets no `-external` and no `-bypass` router, and HTTP basic auth is on. Port 8787 is published on the Unraid host for LAN access and stays off the internet.

## Reference line speed

`REFERENCE_DOWN_MBPS` and `REFERENCE_UP_MBPS` are the connection's own rated throughput, 600 and 300, so a result reads as a share of what the line can actually deliver. Upstream defaults to 500/200.
