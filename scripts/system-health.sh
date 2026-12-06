#!/usr/bin/env bash
# Linux system health monitor. Requires: bash, awk, coreutils, procps, df.

set -u

CPU_THRESHOLD="${CPU_THRESHOLD:-80}"
MEMORY_THRESHOLD="${MEMORY_THRESHOLD:-80}"
DISK_THRESHOLD="${DISK_THRESHOLD:-80}"
PROCESS_THRESHOLD="${PROCESS_THRESHOLD:-300}"
LOG_FILE="${LOG_FILE:-./system-health.log}"
ALERTED=0

alert() {
    local message="$1"
    printf '[ALERT] %s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$message" | tee -a "$LOG_FILE"
    ALERTED=1
}

info() {
    printf '[INFO]  %s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1"
}

for cmd in awk df free ps; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Missing required command: $cmd" >&2
        exit 2
    fi
done

for threshold in "$CPU_THRESHOLD" "$MEMORY_THRESHOLD" "$DISK_THRESHOLD"; do
    if ! [[ "$threshold" =~ ^[0-9]+$ ]] || (( threshold < 0 || threshold > 100 )); then
        echo "Invalid threshold value: $threshold" >&2
        exit 2
    fi
done

if ! [[ "$PROCESS_THRESHOLD" =~ ^[0-9]+$ ]] || (( PROCESS_THRESHOLD < 1 )); then
    echo "Invalid process threshold value: $PROCESS_THRESHOLD" >&2
    exit 2
fi

# Average CPU busy percentage over a one-second sample using /proc/stat.
read -r _ user1 nice1 system1 idle1 iowait1 irq1 softirq1 steal1 _ < /proc/stat
total1=$((user1 + nice1 + system1 + idle1 + iowait1 + irq1 + softirq1 + steal1))
sleep 1
read -r _ user2 nice2 system2 idle2 iowait2 irq2 softirq2 steal2 _ < /proc/stat
total2=$((user2 + nice2 + system2 + idle2 + iowait2 + irq2 + softirq2 + steal2))
idle_delta=$(((idle2 + iowait2) - (idle1 + iowait1)))
total_delta=$((total2 - total1))

if (( total_delta > 0 )); then
    cpu_usage=$(awk -v idle="$idle_delta" -v total="$total_delta" 'BEGIN { printf "%.0f", (1-idle/total)*100 }')
else
    cpu_usage=0
fi

memory_usage=$(free | awk '/Mem:/ { if ($2 > 0) printf "%.0f", ($3/$2)*100; else print 0 }')
disk_usage=$(df -P / | awk 'NR==2 { gsub(/%/, "", $5); print $5 }')
process_count=$(ps -e --no-headers | wc -l | tr -d ' ')

info "CPU usage: ${cpu_usage}% (threshold: ${CPU_THRESHOLD}%)"
info "Memory usage: ${memory_usage}% (threshold: ${MEMORY_THRESHOLD}%)"
info "Root filesystem usage: ${disk_usage}% (threshold: ${DISK_THRESHOLD}%)"
info "Running processes: ${process_count} (threshold: ${PROCESS_THRESHOLD})"

(( cpu_usage > CPU_THRESHOLD )) && alert "CPU usage exceeded threshold: ${cpu_usage}%"
(( memory_usage > MEMORY_THRESHOLD )) && alert "Memory usage exceeded threshold: ${memory_usage}%"
(( disk_usage > DISK_THRESHOLD )) && alert "Disk usage exceeded threshold: ${disk_usage}%"
(( process_count > PROCESS_THRESHOLD )) && alert "Process count exceeded threshold: ${process_count}"

if (( ALERTED == 1 )); then
    exit 1
fi

info "System health check completed."
