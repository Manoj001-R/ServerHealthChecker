#!/bin/bash

# Automated Server Health Check with Overall Status
REPORT="/tmp/server_health_$(date +%F_%T).log"
HOST=$(hostname)

# Thresholds
CPU_THRESHOLD=80
MEM_THRESHOLD=90
DISK_THRESHOLD=90

# Collect metrics
CPU_LOAD=$(uptime | awk -F'load average:' '{print $2}' | cut -d, -f1 | xargs | cut -d. -f1)
MEM_USED=$(free | awk '/Mem:/ {printf("%.0f", $3/$2 * 100)}')
DISK_USED=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')

# Initialize score
SCORE=100

# CPU check
if [ "$CPU_LOAD" -gt "$CPU_THRESHOLD" ]; then
  SCORE=$((SCORE-20))
fi

# Memory check
if [ "$MEM_USED" -gt "$MEM_THRESHOLD" ]; then
  SCORE=$((SCORE-20))
fi

# Disk check
if [ "$DISK_USED" -gt "$DISK_THRESHOLD" ]; then
  SCORE=$((SCORE-20))
fi

# Service checks
SERVICE_SCORE=0
SERVICES=("docker" "nginx" "mysql")
for service in "${SERVICES[@]}"; do
    if systemctl list-unit-files | grep -q "$service"; then
        systemctl is-active --quiet $service && SERVICE_SCORE=$((SERVICE_SCORE+1))
    fi
done
if [ "$SERVICE_SCORE" -lt "${#SERVICES[@]}" ]; then
  SCORE=$((SCORE-20))
fi

# Network checks
NET_SCORE=0
TARGETS=("8.8.8.8" "google.com" "github.com")
for target in "${TARGETS[@]}"; do
    if ping -c 2 -W 2 $target > /dev/null 2>&1; then
        NET_SCORE=$((NET_SCORE+1))
    fi
done
if [ "$NET_SCORE" -lt "${#TARGETS[@]}" ]; then
  SCORE=$((SCORE-20))
fi

# Final verdict
if [ "$SCORE" -ge 80 ]; then
  STATUS="Healthy"
elif [ "$SCORE" -ge 50 ]; then
  STATUS="Warning"
else
  STATUS="Unhealthy"
fi

# Write report
{
echo "===== Server Health Report ====="
echo "Date: $(date)"
echo "Hostname: $HOST"
echo ""
echo "CPU Load: $CPU_LOAD (Threshold: $CPU_THRESHOLD)"
echo "Memory Usage: $MEM_USED% (Threshold: $MEM_THRESHOLD%)"
echo "Disk Usage: $DISK_USED% (Threshold: $DISK_THRESHOLD%)"
echo ""
echo "Service Checks:"
for service in "${SERVICES[@]}"; do
    if systemctl list-unit-files | grep -q "$service"; then
        systemctl is-active --quiet $service && \
            echo "$service: Running" || echo "$service: NOT Running"
    else
        echo "$service: Not Installed"
    fi
done
echo ""
echo "Network Connectivity:"
for target in "${TARGETS[@]}"; do
    if ping -c 2 -W 2 $target > /dev/null 2>&1; then
        echo "$target: Reachable"
    else
        echo "$target: Unreachable"
    fi
done
echo ""

echo "Overall Health Score: $SCORE%"
echo "Server Status: $STATUS"
} > "$REPORT"

echo ""

# Top Processes
echo "Top 5 CPU-consuming processes:" >> $REPORT
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6 >> $REPORT
echo "" >> $REPORT

echo "Top 5 Memory-consuming processes:" >> $REPORT
ps -eo pid,comm,%cpu,%mem --sort=-%mem | head -n 6 >> $REPORT
echo "" >> $REPORT


echo ""

# Security Checks
echo "Recent Failed Login Attempts:" >> $REPORT
grep "Failed password" /var/log/auth.log | tail -n 5 >> $REPORT || echo "No failed login attempts found" >> $REPORT
echo "" >> $REPORT

echo "Firewall Status:" >> $REPORT
(ufw status || iptables -L) >> $REPORT 2>/dev/null
echo "" >> $REPORT

echo "Critical Ports Check:" >> $REPORT
for port in 22 80 443; do
    if ss -tuln | grep -q ":$port "; then
        echo "Port $port: OPEN" >> $REPORT
    else
        echo "Port $port: CLOSED" >> $REPORT
    fi
done
echo "" >> $REPORT


echo ""

# Log Analysis
echo "System Log Errors/Warnings (last 24h):" >> $REPORT
journalctl --since "24 hours ago" | grep -Ei "error|warning" | tail -n 20 >> $REPORT || echo "No critical log events found" >> $REPORT
echo "" >> $REPORT




echo ""

# Package & Update Status
echo "Package & Update Status:" >> $REPORT

# Try apt first, fallback to yum
if command -v apt >/dev/null 2>&1; then
    UPDATES=$(apt list --upgradable 2>/dev/null | tail -n +2)
    COUNT=$(echo "$UPDATES" | wc -l)

    echo "Total Pending Updates: $COUNT" >> $REPORT

    if [ "$COUNT" -gt 0 ]; then
        echo "Showing first 10 updates:" >> $REPORT
        echo "$UPDATES" | head -n 10 >> $REPORT
        if [ "$COUNT" -gt 10 ]; then
            echo "... ($((COUNT-10)) more updates not shown)" >> $REPORT
        fi
    else
        echo "No pending updates." >> $REPORT
    fi

elif command -v yum >/dev/null 2>&1; then
    UPDATES=$(yum check-update 2>/dev/null)
    COUNT=$(echo "$UPDATES" | grep -v "^$" | wc -l)

    echo "Total Pending Updates: $COUNT" >> $REPORT
    echo "$UPDATES" | head -n 10 >> $REPORT
    if [ "$COUNT" -gt 10 ]; then
        echo "... ($((COUNT-10)) more updates not shown)" >> $REPORT
    fi
else
    echo "No package manager detected (apt/yum)." >> $REPORT
fi

echo "" >> $REPORT



echo ""

# Network Performance
echo "Network Latency (ping google.com):" >> $REPORT
ping -c 4 google.com >> $REPORT 2>/dev/null || echo "Ping failed" >> $REPORT
echo "" >> $REPORT

echo "Bandwidth Usage (vnstat):" >> $REPORT
vnstat --oneline >> $REPORT 2>/dev/null || echo "vnstat not installed" >> $REPORT
echo "" >> $REPORT

# Backup Verification
BACKUP_DIR="/var/backups"
echo "Backup Verification:" >> $REPORT
if [ -d "$BACKUP_DIR" ]; then
    LAST_BACKUP=$(ls -lt $BACKUP_DIR | head -n 2 | tail -n 1 | awk '{print $6,$7,$8}')
    echo "Last Backup: $LAST_BACKUP" >> $REPORT
else
    echo "Backup directory not found" >> $REPORT
fi
echo "" >> $REPORT


echo ""




# Custom Alerts
CPU_ALERT="\033[31m" # Red
MEM_ALERT="\033[33m" # Yellow
DISK_ALERT="\033[32m" # Green
RESET="\033[0m"

echo -e "CPU Usage: ${CPU_ALERT}$CPU_LOAD${RESET}" >> $REPORT
echo -e "Memory Usage: ${MEM_ALERT}$MEM_USED%${RESET}" >> $REPORT
echo -e "Disk Usage: ${DISK_ALERT}$DISK_USED%${RESET}" >> $REPORT


echo "Health check completed. Report saved to $REPORT"





