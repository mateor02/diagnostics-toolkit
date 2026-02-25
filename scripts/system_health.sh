#!/bin/bash

REPORT="output/health_$(hostname)_$(date +%Y%m%d_%H%M%S).txt"

# uname gives system information, -r flag means release which specifically give you the kernel version number echo "==== SYSTEM HEALTH SNAPSHOT ====" > "$REPORT"
# uptime tells you how long the system has been running since last reboot, -p flag means pretty which formats it in a human-readable way
echo "Timestamp: $(date)" >> "$REPORT"
echo "Hostname: $(hostname)" >> "$REPORT"
echo "Kernel: $(uname -r)" >> "$REPORT"
echo "Uptime: $(uptime -p)" >> "$REPORT"
echo "" >> "$REPORT"

# ps shows running processes (process status)
# a show all processes from all users (all)
# u show detailed information like CPU and memory usage in user friendly output (user-oriented)
# x include processes that aren't attatched to a terminal (eXcept)

# --sort=-%cpu sort by CPU usage, - descending
# | head -11 pipes the output and takes only the first 11 lines (first line will be column header row)
echo "--- CPU Usage (Top 10 Processes) ---" >> "$REPORT"
ps aux --sort=-%cpu | head -11 >> "$REPORT"
echo "" >> "$REPORT"

# free shows how much memory (RAM) your system has now, how much is being used, and how much is available
# -h means human readable, instead of showing bytes show gigs
echo "--- Memory Usage ---" >> "$REPORT"
free -h >> "$REPORT"
echo "" >> "$REPORT"

echo "--- Top Memory Consumers ---" >> "$REPORT"
ps aux --sort=-%mem | head -6 >> "$REPORT"
echo "" >> "$REPORT"

# lsub - list USB, shows all USB devices connected to the system
# 2 refers to standard error. In Linux, every command has two output streams: 1 is standard output (the normal results) and 2 is the standard error (error messages), this specifically targets stream 2
# > redirects taht stream somewhere
# /dev/null is a special file in Linux that's basically a black hole, anything sent here dissapears
# all together, if this command produces any error messages, throw them away silently
echo "--- USB Devices ---" >> "$REPORT"
lsusb 2>/dev/null >> "$REPORT" || echo "lsusb not available" >> "$REPORT"
echo "" >> "$REPORT"

# ip addr - shows all network interfaces on you system and their IP addresses
	# lo - loopback (system talking to itself), eth0 is a wired ethernet connection, wlan0 is wifi
# 2>/dev/null - throw away error messages silently
# iconfig - interface congiguration, shows network interfaces and their addresses
	# ip addr is the modern command, but other Linux systems might not have it and only have ifconfig
echo "--- Network Interfaces ---" >> "$REPORT"
ip addr 2>/dev/null >> "$REPORT" || ifconfig >> "$REPORT"
echo "" >> "$REPORT"

# dmesg - diagnostic messages, prints the kernels message buffer
	# basically a log of everything the kernel has been doing - hardware detection, driver loading, errors, warnings, device connections and disconnections
	# gives a list of numbers which are seconds since boot
# pipees all messages into tail -20 which grabs only the last 20 lines (full dmseg can be hundreds or thousands of lines, so usually you only want most recent)
# 2>/dev/null - on some systems dmseg requires root/sudo permissions to run
	# if you are not root, it throws a permission error, this hides the error so the report stays clean
### In QA context, dmesg is super valuable:
	# If a touchscreen stopped working, a USB device disconnected, or a display driver crashed, dmesg is often the first place you'd look because the kernel logs those hardware-level events directly
echo "--- Recent Kernel Messages (Last 20) ---" >> "$REPORT"
dmesg | tail -20 >> "$REPORT" 2>/dev/null
echo "" >> "$REPORT"

# system control, manages services which are programs that run in the background on Linux (wifi management, bluetooth, audio, display manager, etc.
# --failed, tells systemctl, only show me services that crashed or failed to start
### In QA context, if a customer reports bluetooth wont connect and you run this command and see bluetooth.service, you immediately identified the problem
### systemctl restart bluetooth.service to restart failed service, or systemctl status bluetooth.service to get detailed infor about one specific service
echo "--- Failed Systemd Services ---" >> "$REPORT"
systemctl --failed 2>/dev/null >> "$REPORT" || echo "systemctl not available" >> "$REPORT"

echo "Snapshot saved to $REPORT"

