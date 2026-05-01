# Server Health Checker

An automated Bash script that performs comprehensive health monitoring of your Linux server. It generates detailed reports on system resources, services, and network connectivity.

---

## Overview

The Server Health Checker is a lightweight, self-contained Bash script that evaluates server health by monitoring critical system metrics and services. It generates a timestamped health report with an overall status verdict (Healthy, Warning, or Unhealthy).

---

## Features

- CPU Load Monitoring: Tracks current CPU load against configurable thresholds
- Memory Usage Analysis: Monitors RAM consumption with alert thresholds
- Disk Space Monitoring: Checks disk utilization on the root filesystem
- Service Health Checks: Verifies status of critical services (Docker, Nginx, MySQL)
- Network Connectivity Testing: Pings multiple targets to verify internet connectivity
- Overall Health Score: Calculates a comprehensive health score (0-100%)
- Detailed Logging: Generates timestamped reports saved to `/tmp/`
- Flexible Thresholds: Easily configurable alert limits for CPU, memory, and disk

---

## Demo Output

### Image 1: Script Execution
![Script Execution](image.png)

Running the serverHealthcheck.sh script and checking the generated health report.

---

### Image 2: Health Report Details
![Health Report](image2.png)

Sample server health report showing CPU, memory, disk usage, and service status checks.

---

### Image 3: Process Monitoring
![Process Monitoring](image3.png)

Top CPU and memory-consuming processes, failed login attempts, firewall status, and critical port checks.

---

### Image 4: System Logs and Updates
![System Logs](image4.png)

System log errors and warnings from the last 24 hours and pending package updates.

---

### Image 5: Network and Performance Metrics
![Network Metrics](image5.png)

Network latency tests to Google, bandwidth usage, backup verification, and final resource metrics.

---

## Output Verification

All images displayed above document the complete server health checking process from initial execution through detailed analysis and reporting.

---

## Quick Start

### Installation

1. **Download the script**:
   ```bash
   cd ~/Downloads
   git clone https://github.com/yourusername/ServerhealthChecker.git
   cd ServerhealthChecker
   ```

2. **Make it executable**:
   ```bash
   chmod +x serverHealthcheck.sh
   ```

### Running the Script

**Basic execution**:
```bash
./serverHealthcheck.sh
```

**View the generated report**:
```bash
cat /tmp/server_health_YYYY-MM-DD_HH:MM:SS.log
```

---

## Monitoring Metrics

### 1. **Resource Usage**
| Metric | Threshold | Impact |
|--------|-----------|--------|
| CPU Load | 80% | -20 points if exceeded |
| Memory Usage | 90% | -20 points if exceeded |
| Disk Usage | 90% | -20 points if exceeded |

### 2. **Service Checks**
Monitors the following services:
- `docker` - Container runtime
- `nginx` - Web server
- `mysql` - Database server

**Penalty**: -20 points if any service is not running

### 3. **Network Connectivity**
Tests connectivity to:
- `8.8.8.8` - Google DNS
- `google.com` - Web connectivity
- `github.com` - External repository access

**Penalty**: -20 points if any target is unreachable

---

## Health Status Interpretation

| Score | Status | Meaning |
|-------|--------|----------|
| ≥ 80% | Healthy | All systems operating normally |
| 50-79% | Warning | Some issues detected, monitor closely |
| < 50% | Unhealthy | Critical issues, immediate action required |

---

## Report Format

The script generates a detailed report with the following sections:

```
===== Server Health Report =====
Date: [Timestamp]
Hostname: [Server Name]

CPU Load: [Value] (Threshold: 80)
Memory Usage: [Value]% (Threshold: 90%)
Disk Usage: [Value]% (Threshold: 90%)

Service Checks:
docker: [Status]
nginx: [Status]
mysql: [Status]

Network Connectivity:
8.8.8.8: [Status]
google.com: [Status]
github.com: [Status]

Overall Health Score: [Score]%
Server Status: [Healthy/Warning/Unhealthy]
```

---

## Configuration

Edit the script to customize thresholds:

```bash
# Thresholds (lines 6-8)
CPU_THRESHOLD=80        # Modify CPU threshold
MEM_THRESHOLD=90        # Modify Memory threshold
DISK_THRESHOLD=90       # Modify Disk threshold

# Services (line 30)
SERVICES=("docker" "nginx" "mysql")  # Add/remove services

# Network Targets (line 44)
TARGETS=("8.8.8.8" "google.com" "github.com")  # Modify targets
```

---

## Requirements

- **Bash** 4.0+
- **Linux** system (Ubuntu, CentOS, Debian, etc.)
- **systemctl** for service checks
- **ping** utility for network tests
- **Standard utilities**: `uptime`, `free`, `df`

---

## Automation with Cron

Schedule the health checker to run automatically:

1. **Edit crontab**:
   ```bash
   crontab -e
   ```

2. **Add a daily job at 2 AM**:
   ```bash
   0 2 * * * /home/user/ServerhealthChecker/serverHealthcheck.sh
   ```

3. **Check every 30 minutes**:
   ```bash
   */30 * * * * /home/user/ServerhealthChecker/serverHealthcheck.sh
   ```

---

## Report Location

Reports are saved with timestamps for easy archival:
- **Location**: `/tmp/server_health_YYYY-MM-DD_HH:MM:SS.log`
- **Example**: `/tmp/server_health_2026-05-01_07:51:44.log`

---

## Troubleshooting

### Permission Denied
```bash
chmod +x serverHealthcheck.sh
```

### Command Not Found (systemctl)
Some systems may use different init systems. Modify service checks for compatibility.

### Reports Not Saving
Ensure `/tmp/` directory exists and has write permissions:
```bash
ls -la /tmp/
```

---

## Example Workflow

1. **Run the script**:
   ```bash
   ./serverHealthcheck.sh
   ```

2. **Monitor output**:
   ```bash
   Health check completed. Report saved to /tmp/server_health_2026-05-01_07:51:44.log
   ```

3. **Review the report**:
   ```bash
   cat /tmp/server_health_2026-05-01_07:51:44.log
   ```

4. **Take action based on status**:
   - Healthy: Continue normal operations
   - Warning: Investigate and plan upgrades
   - Unhealthy: Immediate attention required

---

## Contributing

Want to improve this script? Feel free to:
- Add more health checks (e.g., SSL certificate expiration, log file sizes)
- Integrate with monitoring tools (Prometheus, Grafana)
- Add email/Slack notifications
- Create a web dashboard for reports

---

## License

This project is open source and available under the MIT License.

---

## Author

Created for system administrators and DevOps engineers who need quick, automated server health insights.

---

## Support and Issues

For questions or issues:
- Check the troubleshooting section above
- Review the script comments for detailed explanations
- Ensure all required utilities are installed

---

**Last Updated**: May 1, 2026  
**Status**: Production Ready
