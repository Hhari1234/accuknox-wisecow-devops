# Problem Statement 2 – System and Application Health Monitoring

## Objective 1: System Health Monitoring

File: `scripts/system-health.sh`

Checks CPU usage from `/proc/stat`, memory usage with `free`, root filesystem usage with `df`, and running process count with `ps`. Thresholds are configurable through environment variables. The script logs timestamped results and exits 0 when healthy, 1 when a threshold is exceeded, and 2 for missing dependencies or invalid configuration.

```bash
chmod +x scripts/system-health.sh
./scripts/system-health.sh
```

## Objective 4: Application Health Monitoring – Bash

File: `scripts/application-health-check.sh`

Uses curl to check an HTTP or HTTPS endpoint. It supports expected HTTP status and optional expected response text, timeout configuration, logging, and exit codes 0, 1 and 2.

```bash
chmod +x scripts/application-health-check.sh
./scripts/application-health-check.sh http://localhost:4499/
```

## Additional Python Application Health Checker

File: `scripts/application_health.py`

Uses only the Python standard library. It accepts a URL, expected HTTP status and timeout.

```bash
python scripts/application_health.py http://localhost:4499/
python scripts/application_health.py http://localhost:4499/ --expected-status 200 --timeout 10
```

## Unit tests

File: `tests/test_application_health.py`

The six tests cover HTTP 200, HTTP 404, HTTP 500, timeout, invalid URL, and connection refused.

```bash
python -m unittest discover -s tests -v
```
