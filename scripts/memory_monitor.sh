
#!/bin/bash

# Memory Monitoring Script

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$PROJECT_DIR/config/monitoring.conf"

if [[ -f "$CONFIG_FILE" ]]; then
    source "$CONFIG_FILE"
else
    echo "ERROR: Configuration file not found!"
    exit 1
fi

MEMORY_WARNING_THRESHOLD=${MEMORY_WARNING_THRESHOLD:-80}
MEMORY_CRITICAL_THRESHOLD=${MEMORY_CRITICAL_THRESHOLD:-90}

echo "=========================================="
echo "         MEMORY USAGE MONITOR"
echo "=========================================="
echo "Date & Time: $(date)"
echo

read -r TOTAL USED FREE <<< "$(free -m | awk '/^Mem:/ {print $2, $3, $4}')"

AVAILABLE=$(free -m | awk '/^Mem:/ {print $7}')
USED_PERCENT=$(( (USED * 100) / TOTAL ))

if (( USED_PERCENT >= MEMORY_CRITICAL_THRESHOLD )); then
    STATUS="CRITICAL"
elif (( USED_PERCENT >= MEMORY_WARNING_THRESHOLD )); then
    STATUS="WARNING"
else
    STATUS="NORMAL"
fi

echo "Total Memory     : ${TOTAL} MB"
echo "Used Memory      : ${USED} MB"
echo "Free Memory      : ${FREE} MB"
echo "Available Memory : ${AVAILABLE} MB"
echo "Usage            : ${USED_PERCENT}%"
echo "Status           : ${STATUS}"

echo
echo "=========================================="
echo "       MEMORY MONITORING COMPLETED"
echo "=========================================="

