#!/bin/bash
# Captures a system health snapshot for diagnostics

REPORT="output/health_$(hostname)_$(date +%Y%m%d_%H%M%S).txt"

echo "==== SYSTEM HEALTH SNAPSHOT ====" > "$REPORT"
echo "Timestamp: $(date)" >> "$REPORT"
echo "Hostname: $(hostname)" >> "$REPORT"
echo "Kernel: $(uname -r)" >> "$REPORT"
echo "Uptime: $(uptime -p)" >> "$REPORT"
echo "" >> "$REPORT"

# ps aux: show all running processes with CPU/memory details
# --sort=-%cpu: sort by highest CPU usage first
echo "--- CPU Usage (Top 10 Processes) ---" >> "$REPORT"
ps aux --sort=-%cpu | head -11 >> "$REPORT"
echo "" >> "$REPORT"

echo "--- Memory Usage ---" >> "$REPORT"
free -h >> "$REPORT"
echo "" >> "$REPORT"

# Top 5 processes by memory usage
echo "--- Top Memory Consumers ---" >> "$REPORT"
ps aux --sort=-%mem | head -6 >> "$REPORT"
echo "" >> "$REPORT"

# List connected USB devices; fallback message if lsusb unavailable
echo "--- USB Devices ---" >> "$REPORT"
lsusb 2>/dev/null >> "$REPORT" || echo "lsusb not available" >> "$REPORT"
echo "" >> "$REPORT"

# Show network interfaces; fall back to ifconfig on older systems
echo "--- Network Interfaces ---" >> "$REPORT"
ip addr 2>/dev/null >> "$REPORT" || ifconfig >> "$REPORT"
echo "" >> "$REPORT"

# Recent kernel messages — useful for diagnosing hardware/driver issues
echo "--- Recent Kernel Messages (Last 20) ---" >> "$REPORT"
dmesg | tail -20 >> "$REPORT" 2>/dev/null
echo "" >> "$REPORT"

# systemctl manages background services (wifi, bluetooth, audio, etc.)
# --failed shows only services that crashed or failed to start
echo "--- Failed Systemd Services ---" >> "$REPORT"
systemctl --failed 2>/dev/null >> "$REPORT" || echo "systemctl not available" >> "$REPORT"

echo "Snapshot saved to $REPORT"
