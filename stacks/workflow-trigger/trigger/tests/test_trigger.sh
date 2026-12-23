#!/bin/sh
# self-check-inputs: stacks/workflow-trigger/trigger/
# Self-check for trigger.sh against a fake curl. Run: sh stacks/workflow-trigger/trigger/tests/test_trigger.sh
# check() evals its expression, so the single quotes are meant.
# shellcheck disable=SC2016
set -u

HERE="$(cd "$(dirname "$0")" && pwd)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
mkdir "$T/bin"
cat >"$T/bin/curl" <<'EOF'
#!/bin/sh
echo "$*" >"$T/args"
cat >"$T/stdin"
printf '%s' "${FAKE_CODE:-204}"
exit "${FAKE_EXIT:-0}"
EOF
chmod +x "$T/bin/curl"
export T

FAILS=0
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; FAILS=$((FAILS + 1)); fi }

run() {
    rm -f "$T/beat"
    PATH="$T/bin:$PATH" GITHUB_DISPATCH_TOKEN=sekrit DISPATCH_REPO=owner/repo DISPATCH_WORKFLOW=w.yaml \
        HEARTBEAT="$T/beat" TRIGGER_ONCE=1 sh "$HERE/../trigger.sh" >"$T/log" 2>&1
}

run
check "dispatches main of the named workflow" 'grep -q "https://api.github.com/repos/owner/repo/actions/workflows/w.yaml/dispatches" "$T/args" && grep -qF "{\"ref\":\"main\"}" "$T/args"'
check "sends the token on stdin, not argv" 'grep -q "Bearer sekrit" "$T/stdin" && ! grep -q sekrit "$T/args"'
check "an accepted dispatch writes the heartbeat" '[ -f "$T/beat" ]'

FAKE_CODE=200 run
check "200 counts as accepted" '[ -f "$T/beat" ]'

FAKE_CODE=401 run
check "a refused token leaves no heartbeat" '[ ! -f "$T/beat" ]'
check "a refused token is logged without the token" 'grep -q "HTTP 401" "$T/log" && ! grep -q sekrit "$T/log"'

FAKE_CODE=000 FAKE_EXIT=6 run
check "a network failure leaves no heartbeat" '[ ! -f "$T/beat" ]'

PATH="$T/bin:$PATH" GITHUB_DISPATCH_TOKEN="" DISPATCH_REPO=owner/repo DISPATCH_WORKFLOW=w.yaml TRIGGER_ONCE=1 sh "$HERE/../trigger.sh" >/dev/null 2>&1
check "a missing token exits non-zero" '[ $? -ne 0 ]'

[ "$FAILS" -eq 0 ] || { echo "$FAILS check(s) failed"; exit 1; }
