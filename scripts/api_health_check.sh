#!/bin/bash

# ==========================================================
# API HEALTH CHECK SCRIPT
# Purpose: Monitor HTTP API availability and performance.
# ==========================================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$PROJECT_DIR/config/monitoring.conf"

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "ERROR: Configuration file not found!"
    exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
    echo "ERROR: curl is not installed!"
    exit 1
fi

source "$CONFIG_FILE"

if [[ -z "${API_ENDPOINTS:-}" ]]; then
    echo "ERROR: API_ENDPOINTS is not configured!"
    exit 1
fi

EXPECTED_STATUS=${API_EXPECTED_STATUS:-200}
CONNECT_TIMEOUT=${API_CONNECT_TIMEOUT:-5}
MAX_TIMEOUT=${API_MAX_TIMEOUT:-10}

PASS_COUNT=0
WARNING_COUNT=0
FAIL_COUNT=0

echo "=================================================="
echo "               API HEALTH CHECK"
echo "=================================================="
echo "Hostname : $(hostname)"
echo "Date     : $(date)"
echo

for endpoint in $API_ENDPOINTS
do
    echo "--------------------------------------------------"
    echo "API Endpoint: $endpoint"
    echo "--------------------------------------------------"

    RESULT=$(curl -sS -o /dev/null \
        -w "%{http_code} %{time_total}" \
        --connect-timeout "$CONNECT_TIMEOUT" \
        --max-time "$MAX_TIMEOUT" \
        "$endpoint" 2>/dev/null)

    CURL_EXIT=$?

    HTTP_STATUS=$(awk '{print $1}' <<< "$RESULT")
    RESPONSE_TIME=$(awk '{print $2}' <<< "$RESULT")

    if [[ $CURL_EXIT -ne 0 ]]; then
        echo "Status        : UNAVAILABLE"
        echo "Curl Exit Code: $CURL_EXIT"
        echo "Result        : FAIL"
        ((FAIL_COUNT++))

    elif [[ "$HTTP_STATUS" != "$EXPECTED_STATUS" ]]; then
        echo "HTTP Status   : $HTTP_STATUS"
        echo "Response Time : ${RESPONSE_TIME}s"
        echo "Expected      : $EXPECTED_STATUS"
        echo "Result        : WARNING"
        ((WARNING_COUNT++))

    else
        echo "HTTP Status   : $HTTP_STATUS"
        echo "Response Time : ${RESPONSE_TIME}s"
        echo "Result        : PASS"
        ((PASS_COUNT++))
    fi

    echo
done

echo "=================================================="
echo "                 API SUMMARY"
echo "=================================================="
echo "APIs Passed   : $PASS_COUNT"
echo "APIs Warning  : $WARNING_COUNT"
echo "APIs Failed   : $FAIL_COUNT"
echo "Total Checked : $((PASS_COUNT + WARNING_COUNT + FAIL_COUNT))"
echo "=================================================="
echo "           API HEALTH CHECK COMPLETED"
echo "=================================================="

if (( FAIL_COUNT > 0 )); then
    exit 2
elif (( WARNING_COUNT > 0 )); then
    exit 1
fi

exit 0
