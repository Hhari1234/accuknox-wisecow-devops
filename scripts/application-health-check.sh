#!/usr/bin/env bash
# Check application availability using HTTP status code and optional response text.
# Requires curl.

set -u

URL="${1:-}"
EXPECTED_STATUS="${EXPECTED_STATUS:-200}"
EXPECTED_TEXT="${EXPECTED_TEXT:-}"
TIMEOUT_SECONDS="${TIMEOUT_SECONDS:-10}"
LOG_FILE="${LOG_FILE:-./application-health.log}"

if [[ -z "$URL" ]]; then
    echo "Usage: $0 <http-or-https-url>" >&2
    echo "Optional environment variables: EXPECTED_STATUS=200 EXPECTED_TEXT='healthy' TIMEOUT_SECONDS=10 LOG_FILE=..." >&2
    exit 2
fi

if ! command -v curl >/dev/null 2>&1; then
    echo "curl is required but was not found." >&2
    exit 2
fi

timestamp=$(date '+%Y-%m-%d %H:%M:%S')
tmp_body=$(mktemp)
trap 'rm -f "$tmp_body"' EXIT

http_status=$(curl --silent --show-error --location \
    --connect-timeout "$TIMEOUT_SECONDS" \
    --max-time "$TIMEOUT_SECONDS" \
    --output "$tmp_body" \
    --write-out '%{http_code}' \
    "$URL" 2>/dev/null) || http_status="000"

status_ok=false
if [[ "$http_status" == "$EXPECTED_STATUS" ]]; then
    status_ok=true
fi

content_ok=true
if [[ -n "$EXPECTED_TEXT" ]]; then
    if ! grep -Fq -- "$EXPECTED_TEXT" "$tmp_body"; then
        content_ok=false
    fi
fi

if [[ "$status_ok" == true && "$content_ok" == true ]]; then
    message="[UP] ${URL} returned HTTP ${http_status}; checks passed."
    printf '%s %s\n' "$timestamp" "$message" | tee -a "$LOG_FILE"
    exit 0
fi

message="[DOWN] ${URL}; HTTP ${http_status}; expected HTTP ${EXPECTED_STATUS}; expected content matched: ${content_ok}."
printf '%s %s\n' "$timestamp" "$message" | tee -a "$LOG_FILE"
exit 1
