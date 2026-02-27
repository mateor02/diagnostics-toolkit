# Infotainment Diagnostics Toolkit

A collection of bash scripts for analyzing system logs, monitoring processes, capturing system health snapshots, and generating structured bug reports for firmware QA.

## Overview

This toolkit simulates the diagnostic workflow a QA engineer would use when testing infotainment system firmware. It generates realistic log data, parses it for errors, monitors system health, watches processes in real time, and produces structured bug reports.

## Scripts

### generate_sample_logs.sh
Generates 500 simulated infotainment system log entries with realistic timestamps, severity levels, and component names. Logs span a 2-hour window and include INFO, WARN, ERROR, and CRITICAL events across 8 system components.

### log_analyzer.sh
Parses log files and generates a detailed report including severity breakdown, errors ranked by component, full details on critical events, and the top 5 most active error components. Accepts a custom log file path or defaults to the sample logs.

### system_health.sh
Captures a full system health snapshot including CPU and memory usage, disk space, USB devices, network interfaces, recent kernel messages, and failed system services.

### process_watchdog.sh
Continuously monitors a specified process and logs its CPU and memory usage. Alerts when the process crashes or exceeds a configurable CPU threshold.

### bug_report.sh
Interactive tool that walks through creating a structured bug report with summary, severity, reproduction steps, expected vs actual results, and an automatic system snapshot. Outputs a formatted markdown file.

### run_diagnostics.sh
Master menu that provides access to all toolkit scripts from a single interface. Includes an option to run a full diagnostic suite.

## Usage

Clone the repository and make the scripts executable:
```bash
git clone <your-repo-url>
cd diagnostics-toolkit
chmod +x scripts/*.sh
```

Run the master menu:
```bash
./scripts/run_diagnostics.sh
```

Or run individual scripts:
```bash
./scripts/generate_sample_logs.sh
./scripts/log_analyzer.sh
./scripts/system_health.sh
./scripts/process_watchdog.sh bash
./scripts/bug_report.sh
```

## Sample Output

### Log Analysis Report
```
--- Severity Breakdown ---
INFO: 254
WARN: 121
ERROR: 67
CRITICAL: 58

--- Most Active Error Components (Top 5) ---
     23 audio-service
     18 wifi-manager
     18 touch-input
     17 nav-module
     13 media-player
```

## Tools Used

grep, awk, sed, ps, free, df, dmesg, systemctl, lsusb, pgrep, bc, tee, sort, uniq, head, tail
