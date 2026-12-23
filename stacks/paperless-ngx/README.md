# Paperless-ngx

> Self-hosted document archive with OCR, tagging and full-text search

## Stack Role

This stack directory stores the `compose.yaml`, `README.md`, and tracked `.env.example` for `paperless-ngx`.

## Services

- `paperless-ngx`
- `paperless-ngx-broker`
- `paperless-ngx-db`
- `paperless-ngx-gotenberg`
- `paperless-ngx-tika`

## Network Notes

The web UI is routed through Traefik on the internal router only, so it is reachable from the LAN and Tailscale and never from the internet. Service-to-service traffic uses `smoonet`.

- Preferred internal URL: `http://paperless-ngx:8000`
- Direct host URL: port `8005` on the Unraid host

## Data Persistence

All state lives under `/mnt/user/appdata/paperless-ngx` so the daily appdata backup captures it.

- `data`, `media`, `export`: application state and the document archive
- `consume`: the consume folder, watched recursively with polling (`PAPERLESS_CONSUMER_POLLING_INTERVAL=30`) because the scanner delivers over SMB
- `db`: PostgreSQL data, `broker`: Valkey data

### PostgreSQL major upgrades

The `db` mount is `/var/lib/postgresql`, so each major version keeps its own `<major>/docker` data directory. A new major image does not migrate the old directory and fails to serve the existing data, so run `pg_upgrade` once before the deploy that bumps the image:

1. Stop `paperless-ngx` and `paperless-ngx-db`, then copy `db` aside as a backup.
2. Remove any empty `<new>/docker` left by a failed start.
3. Run `docker run --rm -e PGUSER=paperless -e POSTGRES_INITDB_ARGS="--username=paperless" -v /mnt/user/appdata/paperless-ngx/db:/var/lib/postgresql tianon/postgres-upgrade:<old>-to-<new> --link`. The superuser is `paperless`, not `postgres`, hence the two variables.
4. Copy `<old>/docker/pg_hba.conf` over `<new>/docker/pg_hba.conf` (chown 999:999). initdb writes a default file without the `host all all all scram-sha-256` line the image adds on first init, so the app could not connect otherwise.
5. Deploy, then run `vacuumdb --all --analyze-in-stages --missing-stats-only` in the db container.

Done for 18 to 19 on 2026-11-21.

## OCR

`PAPERLESS_OCR_LANGUAGE=deu+eng`, with the German language pack installed.

## Upstream

- Website: [https://docs.paperless-ngx.com/](https://docs.paperless-ngx.com/)
- GitHub: [https://github.com/paperless-ngx/paperless-ngx](https://github.com/paperless-ngx/paperless-ngx)
