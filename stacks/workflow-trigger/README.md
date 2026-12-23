# Workflow Trigger

> Small cron container that starts a GitHub Actions workflow every hour, because GitHub starts scheduled runs late

## Stack Role

This stack directory stores the `compose.yaml`, `README.md`, and tracked `.env.example` for `workflow-trigger`.

## Services

- `workflow-trigger`

## Upstream

- Website: [https://curl.se/](https://curl.se/)
- GitHub: [https://github.com/curl/curl](https://github.com/curl/curl)

## Operation

GitHub starts `schedule` workflows hours after their cron time. This container sends a [`workflow_dispatch`](https://docs.github.com/en/rest/actions/workflows#create-a-workflow-dispatch-event) once an hour instead, for the `publish-model-list.yaml` workflow that publishes the live Anthropic model list. The workflow keeps a `schedule` trigger as a fallback.

- **Built locally.** `trigger/Dockerfile` adds `curl` to Alpine next to `trigger.sh`. List the two build-context files in the Komodo stack's `config_files`, so a change to them redeploys the stack.
- **Token.** `GITHUB_DISPATCH_TOKEN` in `.env.enc` is a fine-grained personal access token with `Actions: read and write` on the repository that holds the workflow, and no other repository or permission. It expires on 2027-12-23.
- **Token renewal.** Before the expiry date, create a new token with the same repository and permission (GitHub, Settings, Developer settings, Fine-grained tokens), put it in `.env`, encrypt it to `.env.enc`, commit, and check that the log shows `dispatched` after the redeploy. Update the expiry date here.
- **Healthcheck.** Heartbeat marker `/run/workflow-trigger.heartbeat`, touched after GitHub accepted a dispatch; unhealthy after three hours without one. A refused dispatch is retried after five minutes.
- **What healthy means.** The dispatch was accepted. It does not say the workflow run succeeded; GitHub notifies the token owner about a failed run.
- **Monitoring.** An AutoKuma docker monitor (`workflow-trigger - trigger`) is created from the `kuma.*` labels in `compose.yaml`.
- **Tests.** `sh stacks/workflow-trigger/trigger/tests/test_trigger.sh` runs the script against a fake `curl`.
