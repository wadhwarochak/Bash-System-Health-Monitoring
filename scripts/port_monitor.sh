#!/bin/bash

# ==========================================================
# PORT MONITORING SCRIPT
# Purpose: Monitor expected TCP ports and listening services.
# ==========================================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$PROJECT_DIR/config/monitoring.conf"

# Check configuration file
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "ERROR: Configuration file not found!"
    exit 1
fi

# Check required command
if ! command -v ss >/dev/null 2>&1; then
    echo "ERROR: ss command is not installed!"
    exit 1
fi

# Load configuration
source "$CONFIG_FILE"

PORTS=${MONITORED_TCP_PORTS:-"22 80 443 3306"}

PASS_COUNT=0
WARNING_COUNT=0

echo "=================================================="
echo "                PORT MONITOR"
echo "=================================================="
echo "Hostname : $(hostname)"
echo "Date     : $(date)"
echo

# 1. Listening TCP ports
echo "1. LISTENING TCP PORTS"
sudo ss -lntp
echo

# 2. Listening UDP ports
echo "2. LISTENING UDP PORTS"
sudo ss -lnup
echo

# 3. Expected TCP port checks
echo "3. EXPECTED TCP PORT STATUS"

for port in $PORTS
do
    if [[ ! "$port" =~ ^[0-9]+$ ]] || (( port < 1 || port > 65535 )); then
        echo "WARNING: Invalid port configuration: $port"
        ((WARNING_COUNT++))
        continue
    fi

    PROCESS_INFO=$(sudo ss -lntp "sport = :$port" 2>/dev/null | tail -n +2)

    if [[ -n "$PROCESS_INFO" ]]; then
        echo "PASS: Port $port is LISTENING"
        echo "$PROCESS_INFO"
        ((PASS_COUNT++))
    else
        echo "WARNING: Port $port is NOT LISTENING"
        ((WARNING_COUNT++))
    fi

    echo
done

# 4. Summary
echo "=================================================="
echo "                 MONITOR SUMMARY"
echo "=================================================="
echo "Ports Passed   : $PASS_COUNT"
echo "Ports Warning  : $WARNING_COUNT"
echo "=================================================="
echo "           PORT MONITOR COMPLETED"
echo "=================================================="
