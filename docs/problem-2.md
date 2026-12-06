# Problem Statement 2 — Two Bash objectives

The repository implements objectives 1 and 4.

## Objective 1: System Health Monitoring Script

File: `scripts/system-health.sh`

Checks:

- CPU utilization from two samples of `/proc/stat`.
- Memory utilization using `free`.
- Root filesystem usage using `df`.
- Running process count using `ps`.

Thresholds can be configured using environment variables. Defaults are CPU 80%, memory 80%, disk 80%, and 300 running processes.

```bash
chmod +x scripts/system-health.sh
./scripts/system-health.sh
```

Customize thresholds and log path:

```bash
CPU_THRESHOLD=75 MEMORY_THRESHOLD=85 DISK_THRESHOLD=90 \
PROCESS_THRESHOLD=250 LOG_FILE=/tmp/system-health.log \
./scripts/system-health.sh
```

Alerts are printed to the console and appended to the configured log file. The script samples CPU for one second before calculating utilization.

## Objective 4: Application Health Checker

File: `scripts/application-health-check.sh`

Uses `curl` to make an HTTP(S) request, checks the HTTP response status, and optionally verifies expected response content.

```bash
chmod +x scripts/application-health-check.sh
./scripts/application-health-check.sh http://localhost:4499/
```

Check an endpoint that should return a specific body marker:

```bash
EXPECTED_STATUS=200 EXPECTED_TEXT='moo' \
./scripts/application-health-check.sh https://wisecow.example.com/
```

The script reports `[UP]` only when the HTTP status equals `EXPECTED_STATUS` and, when configured, the expected text is present. Otherwise it reports `[DOWN]`. Exit code is 0 for UP, 1 for DOWN, and 2 for usage or missing-dependency errors.

## Test cases to demonstrate

1. Start a reachable HTTP server that returns status 200: expect `[UP]`.
2. Use an unused local port: expect `[DOWN]` and HTTP code `000`.
3. Set `EXPECTED_STATUS=503` for an endpoint returning 200: expect `[DOWN]`.
4. Set an `EXPECTED_TEXT` value that is absent from the response: expect `[DOWN]`.
5. Run the system monitor and show metric output. Lower a threshold temporarily to demonstrate an alert.

Capture actual terminal output for submission; do not fabricate test evidence.

## Python Application Health Checker

File: scripts/application_health.py`n
Uses only the Python standard library. Accepts a URL, optional expected status and timeout, and returns exit code 0 for UP and 1 for DOWN.
