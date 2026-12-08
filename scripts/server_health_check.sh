
#!/bin/bash

# ==========================================
# Server Health Check
# Project: Bash-System-Health-Monitoring
# Purpose: Collect server health information
# ==========================================

echo "=========================================="
echo "         SERVER HEALTH REPORT"
echo "=========================================="

echo "Hostname       : $(hostname)"
echo "Date & Time    : $(date)"
echo "Uptime         : $(uptime -p)"

echo
echo "---------- CPU LOAD ----------"
uptime

echo
echo "---------- MEMORY USAGE ----------"
free -h

echo
echo "---------- DISK USAGE ----------"
df -h

echo
echo "---------- INODE USAGE ----------"
df -i

echo
echo "---------- PROCESS COUNT ----------"
ps -e --no-headers | wc -l

echo
echo "=========================================="
echo "       HEALTH CHECK COMPLETED"
echo "=========================================="
