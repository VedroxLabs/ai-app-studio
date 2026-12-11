#!/usr/bin/env bash
# Run a build command up to 3 times, retrying ONLY when the failure looks like a
# transient network/download problem (Maven 429/5xx, resets, timeouts, DNS).
# Deterministic failures (compile errors, lint crashes, test failures) fail at
# once with the original exit code, so they are not hidden or slowed by retries.
#
#   scripts/retry_on_network.sh flutter build apk --release
set -uo pipefail
[ $# -gt 0 ] || { echo "usage: $0 <command> [args...]" >&2; exit 2; }
NETWORK_RE='Could not (GET|HEAD|download|resolve)|Received status code (429|5[0-9][0-9])|Too Many Requests|Connection (reset|refused|timed out)|Read timed out|connect timed out|SocketTimeoutException|SocketException|UnknownHostException|SSLHandshakeException|Remote host terminated|Premature end of Content-Length|Failed to download|Network is unreachable|Temporary failure in name resolution'
log=$(mktemp)
trap 'rm -f "$log"' EXIT
for attempt in 1 2 3; do
  "$@" 2>&1 | tee "$log"
  status=${PIPESTATUS[0]}
  [ "$status" -eq 0 ] && exit 0
  if ! grep -Eq "$NETWORK_RE" "$log"; then
    echo "::error::'$*' failed (exit $status) with no sign of a network problem; not retrying"
    exit "$status"
  fi
  [ "$attempt" -eq 3 ] && break
  echo "::warning::'$*' attempt $attempt hit a network error; retrying in $((attempt * 30)) s"
  sleep $((attempt * 30))
done
exit "$status"
