
#!/bin/bash

# CPU Load Monitoring Script

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$PROJECT_DIR/config/monitoring.conf"

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "ERROR: Configuration file not found!"
    exit 1
fi

source "$CONFIG_FILE"

CPU_WARNING_THRESHOLD=${CPU_WARNING_THRESHOLD:-70}
CPU_CRITICAL_THRESHOLD=${CPU_CRITICAL_THRESHOLD:-90}

echo "=========================================="
echo "          CPU LOAD MONITOR"
echo "=========================================="
echo "Date & Time: $(date)"
echo

CPU_CORES=$(nproc)
LOAD_AVERAGE=$(awk '{print $1, $2, $3}' /proc/loadavg)
LOAD_1MIN=$(awk '{print $1}' /proc/loadavg)

if [[ -z "$CPU_CORES" || -z "$LOAD_1MIN" ]]; then
    echo "ERROR: Unable to retrieve CPU load information!"
    exit 1
fi

CPU_PERCENT=$(awk -v cpu_load="$LOAD_1MIN" -v cores="$CPU_CORES" \
    'BEGIN {printf "%.0f", (cpu_load / cores) * 100}')

if [[ ! "$CPU_PERCENT" =~ ^[0-9]+$ ]]; then
    echo "ERROR: Invalid CPU load calculation!"
    exit 1
fi

if (( CPU_PERCENT >= CPU_CRITICAL_THRESHOLD )); then
    STATUS="CRITICAL"
elif (( CPU_PERCENT >= CPU_WARNING_THRESHOLD )); then
    STATUS="WARNING"
else
    STATUS="NORMAL"
fi

echo "CPU Cores          : $CPU_CORES"
echo "Load Average       : $LOAD_AVERAGE"
echo "1-Min Load         : $LOAD_1MIN"
echo "Estimated Load     : ${CPU_PERCENT}%"
echo "Status             : $STATUS"

echo
echo "Note: This is a load-based estimate, not actual CPU utilization."

echo
echo "=========================================="
echo "        CPU MONITOR COMPLETED"
echo "=========================================="

