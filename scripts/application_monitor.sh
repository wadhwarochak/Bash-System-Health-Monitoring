#!/bin/bash

# ==========================================================
# APPLICATION MONITORING SCRIPT
# Purpose: Monitor Linux systemd services.
# ==========================================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$PROJECT_DIR/config/monitoring.conf"

# Validate configuration
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "ERROR: Configuration file not found!"
    exit 1
fi

if ! command -v systemctl >/dev/null 2>&1; then
    echo "ERROR: systemctl command not found!"
    exit 1
fi

# Load configuration
source "$CONFIG_FILE"

if [[ -z "${MONITORED_SERVICES:-}" ]]; then
    echo "ERROR: MONITORED_SERVICES is not configured!"
    exit 1
fi

PASS_COUNT=0
WARNING_COUNT=0

echo "=================================================="
echo "             APPLICATION MONITOR"
echo "=================================================="
echo "Hostname : $(hostname)"
echo "Date     : $(date)"
echo

for service in $MONITORED_SERVICES
do
    echo "--------------------------------------------------"
    echo "SERVICE: $service"
    echo "--------------------------------------------------"

    # Check whether the service unit exists
    if ! systemctl list-unit-files "${service}.service" \
        --no-legend --no-pager | grep -q "${service}.service"; then

        echo "Status         : NOT FOUND"
        echo "Result         : WARNING"
        ((WARNING_COUNT++))
        echo
        continue
    fi

    # Check current service state
    ACTIVE_STATE=$(systemctl is-active "${service}.service" 2>/dev/null)
    ENABLED_STATE=$(systemctl is-enabled "${service}.service" 2>/dev/null)
    [[ -n "$ENABLED_STATE" ]] || ENABLED_STATE="unknown"

    echo "Active State   : $ACTIVE_STATE"
    echo "Startup State  : $ENABLED_STATE"

    # Get main process ID
    MAIN_PID=$(systemctl show "${service}.service" \
        --property=MainPID --value 2>/dev/null)

    echo "Main PID       : ${MAIN_PID:-0}"

    # Display process details when a main process exists
    if [[ "$MAIN_PID" =~ ^[1-9][0-9]*$ ]] && \
       ps -p "$MAIN_PID" >/dev/null 2>&1; then

        ps -p "$MAIN_PID" -o user=,comm=,%cpu=,%mem= |
        awk '{printf "Process        : User=%s Command=%s CPU=%s%% Memory=%s%%\n", $1, $2, $3, $4}'
    else
        echo "Process        : No main process information available"
    fi

    # Determine monitoring result
    if [[ "$ACTIVE_STATE" == "active" ]]; then
        echo "Result         : PASS"
        ((PASS_COUNT++))
    else
        echo "Result         : WARNING"
        ((WARNING_COUNT++))
    fi

    echo
done

# Monitoring summary
echo "=================================================="
echo "             APPLICATION SUMMARY"
echo "=================================================="
echo "Services Passed   : $PASS_COUNT"
echo "Services Warning  : $WARNING_COUNT"
echo "Total Monitored   : $((PASS_COUNT + WARNING_COUNT))"
echo "=================================================="
echo "        APPLICATION MONITOR COMPLETED"
echo "=================================================="

if (( WARNING_COUNT > 0 )); then
    exit 1
fi

exit 0
