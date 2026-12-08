
#!/bin/bash

# ==========================================
# Disk Space Monitoring
# Project: Bash-System-Health-Monitoring
# ==========================================

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

source "$PROJECT_DIR/config/monitoring.conf"

echo "=========================================="
echo "         DISK SPACE MONITOR"
echo "=========================================="

echo "Date & Time: $(date)"
echo

while read -r filesystem size used available usage mountpoint
do

    usage=${usage%\%}

    # Skip filesystems without meaningful capacity
    [[ "$usage" =~ ^[0-9]+$ ]] || continue

    if (( usage >= DISK_CRITICAL_THRESHOLD )); then
        status="CRITICAL"
        echo "[CRITICAL] $mountpoint usage is ${usage}%"

    elif (( usage >= DISK_WARNING_THRESHOLD )); then
        status="WARNING"
        echo "[WARNING] $mountpoint usage is ${usage}%"

    else
        status="NORMAL"
        echo "[NORMAL] $mountpoint usage is ${usage}%"
    fi

    echo "Filesystem : $filesystem"
    echo "Total      : $size"
    echo "Used       : $used"
    echo "Available  : $available"
    echo "Mount      : $mountpoint"
    echo "Status     : $status"
    echo "------------------------------------------"

done < <(df -P -h -x tmpfs -x devtmpfs | tail -n +2)

echo
echo "Disk monitoring completed."
