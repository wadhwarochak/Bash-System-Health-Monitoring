#!/bin/bash

# ==========================================================
# PROCESS MONITORING SCRIPT
# Purpose: Identify resource-intensive Linux processes.
# ==========================================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$PROJECT_DIR/config/monitoring.conf"

# Check configuration file
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "ERROR: Configuration file not found!"
    exit 1
fi

# Load monitoring thresholds
source "$CONFIG_FILE"

CPU_THRESHOLD=${PROCESS_CPU_WARNING_THRESHOLD:-80}
MEMORY_THRESHOLD=${PROCESS_MEMORY_WARNING_THRESHOLD:-20}

echo "=================================================="
echo "               PROCESS MONITOR"
echo "=================================================="
echo "Hostname : $(hostname)"
echo "Date     : $(date)"
echo

# 1. Total process count
echo "1. TOTAL PROCESS COUNT"

PROCESS_COUNT=$(ps -e --no-headers | wc -l)

echo "Total Processes: $PROCESS_COUNT"

# 2. Top CPU-consuming processes
echo
echo "2. TOP 5 CPU-CONSUMING PROCESSES"

ps -eo pid,ppid,user,comm,%cpu,%mem --sort=-%cpu | head -n 6

# 3. Top memory-consuming processes
echo
echo "3. TOP 5 MEMORY-CONSUMING PROCESSES"

ps -eo pid,ppid,user,comm,%cpu,%mem --sort=-%mem | head -n 6

# 4. High CPU-consuming processes
echo
echo "4. HIGH CPU-CONSUMING PROCESSES"
echo "Warning Threshold: ${CPU_THRESHOLD}%"

ps -eo pid,comm,%cpu --no-headers |
awk -v threshold="$CPU_THRESHOLD" '
    $3 >= threshold {
        printf "WARNING: PID=%s Process=%s CPU=%s%%\n", $1, $2, $3
        found=1
    }
    END {
        if (!found)
            print "No high CPU-consuming processes found."
    }
'

# 5. High memory-consuming processes
echo
echo "5. HIGH MEMORY-CONSUMING PROCESSES"
echo "Warning Threshold: ${MEMORY_THRESHOLD}%"

ps -eo pid,comm,%mem --no-headers |
awk -v threshold="$MEMORY_THRESHOLD" '
    $3 >= threshold {
        printf "WARNING: PID=%s Process=%s Memory=%s%%\n", $1, $2, $3
        found=1
    }
    END {
        if (!found)
            print "No high memory-consuming processes found."
    }
'

echo
echo "=================================================="
echo "          PROCESS MONITOR COMPLETED"
echo "=================================================="
