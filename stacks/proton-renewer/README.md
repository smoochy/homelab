# Proton Renewer

> Rider that renews the persistent Proton WireGuard profiles in place before they expire, so the keys the VPN stacks hold stay valid

## Stack Role

This stack directory stores the `compose.yaml`, `README.md`, and tracked `.env.example` for `proton-renewer`.

## Services

- `proton-renewer`

## Upstream

- Website: [https://github.com/hatemosphere/protonvpn-wg-confgen](https://github.com/hatemosphere/protonvpn-wg-confgen)
- GitHub: [https://github.com/hatemosphere/protonvpn-wg-confgen](https://github.com/hatemosphere/protonvpn-wg-confgen)

## Operation

The VPN stacks hold Proton WireGuard keys whose certificates expire (365 days for a persistent profile). This rider checks the account once a day and renews every persistent profile that has 14 days or less left, using confgen's `--renew-serial`. Renewal keeps the private key and only issues a new serial and expiry, so nothing in any `.env.enc` changes and no consumer stack is redeployed.

- **Built locally.** `renewer/Dockerfile` builds upstream confgen at a pinned commit with one `sed` patch (the renewal response is decoded into a strictly typed feature struct that older profiles do not fit, so a renewal that succeeded server side reported an error; the patch makes it a loose map) next to `renewer.sh`. A change confined to the context does not move `compose.yaml`, so redeploy the stack by hand.
- **Credentials.** `PROTON_USERNAME` and `PROTON_PASSWORD` live in the stack `.env.enc`. The password reaches confgen through `--password-stdin`, never the command line. The Proton session file sits on the `/data` volume (`HOME=/data`); without it every start is a fresh login, the only path to a CAPTCHA.
- **Session refresh.** confgen refreshes a saved session by itself once less than 7 days remain, so the daily check covers the 30 day Proton session without a separate job.
- **Not on a VPN network.** Proton challenges logins from VPN and datacenter addresses, so the renewer reaches the Proton API directly.
- **Failures.** Wrong password (code 8002) and CAPTCHA (code 9001) alert on Apprise and stop calling Proton until the container is restarted; for a CAPTCHA, solve it in a browser and set `PROTONVPN_HV_TOKEN` first. Anything else alerts and retries hourly. If a renewal ever changes a key the rider alerts and rewrites nothing.
- **Error 2028 (account cap).** The rider cannot see which keys the stacks hold, so it revokes only serials listed in `REVOKE_ALLOWED_SERIALS` (empty by default: alert only). List a serial there only after confirming its key appears in no current `.env.enc`.
- **Healthcheck.** Heartbeat marker `/run/proton-renewer.heartbeat`, touched after a tick whose listing and every due renewal succeeded; unhealthy after 48 hours without one.
- **Monitoring.** An AutoKuma docker monitor (`proton-renewer - renewer`) is created from the `kuma.*` labels in `compose.yaml`; because the container has a heartbeat healthcheck, the monitor goes red when the renewer stops completing ticks.
- **Tests.** `sh stacks/proton-renewer/renewer/tests/test_renewer.sh` runs the renewer against a fake confgen.
