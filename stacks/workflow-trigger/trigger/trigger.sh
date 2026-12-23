#!/bin/sh
# Dispatches a GitHub Actions workflow on a fixed interval, because GitHub starts `schedule` runs hours late (#6188).
set -u

INTERVAL="${DISPATCH_INTERVAL_SECONDS:-3600}"
RETRY_INTERVAL="${DISPATCH_RETRY_SECONDS:-300}"
HEARTBEAT="${HEARTBEAT:-/run/workflow-trigger.heartbeat}"

log() { echo "$(date -u '+%Y-%m-%dT%H:%M:%SZ') $*"; }

if [ -z "${GITHUB_DISPATCH_TOKEN:-}" ] || [ -z "${DISPATCH_REPO:-}" ] || [ -z "${DISPATCH_WORKFLOW:-}" ]; then
    log "error GITHUB_DISPATCH_TOKEN, DISPATCH_REPO and DISPATCH_WORKFLOW are required"
    exit 1
fi

dispatch() {
    # The token goes in on stdin so it never shows up in the process list.
    _code="$(printf 'Authorization: Bearer %s\n' "$GITHUB_DISPATCH_TOKEN" | curl -sS --max-time 30 -o /dev/null -w '%{http_code}' \
        -H @- -H 'Accept: application/vnd.github+json' -d '{"ref":"main"}' \
        "https://api.github.com/repos/$DISPATCH_REPO/actions/workflows/$DISPATCH_WORKFLOW/dispatches")"
    case "$_code" in
    200 | 204) log "info dispatched $DISPATCH_WORKFLOW" ;;
    *)
        log "error dispatch of $DISPATCH_WORKFLOW failed: HTTP $_code"
        return 1
        ;;
    esac
}

while :; do
    if dispatch; then
        : >"$HEARTBEAT"
        _wait="$INTERVAL"
    else
        _wait="$RETRY_INTERVAL"
    fi
    [ -z "${TRIGGER_ONCE:-}" ] || break
    sleep "$_wait"
done
