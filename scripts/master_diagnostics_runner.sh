#!/bin/bash
# Master diagnostics runner — menu for all toolkit scripts

# Get absolute path to scripts directory regardless of where this is run from
# dirname "$0" gets the script's directory, cd into it, pwd gives full path
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=============================="
echo " Infotainment Diagnostics Kit"
echo "=============================="
echo ""
echo "1) Generate sample logs"
echo "2) Analyze logs"
echo "3) System health snapshot"
echo "4) Process watchdog"
echo "5) File bug report"
echo "6) Run full diagnostics (logs + health + analysis)"
echo ""
read -p "Select option [1-6]: " CHOICE

case $CHOICE in
	1) bash "$SCRIPT_DIR/generate_sample_logs.sh" ;;
	2) read -p "Log file path [sample-logs/infotainment.log]: " LOG
	   bash "$SCRIPT_DIR/log_analyzer.sh" "${LOG:-sample-logs/infotainment.log}" ;;
	3) bash "$SCRIPT_DIR/system_health.sh" ;;
	4) read -p "Process name to watch: " PROC
	   bash "$SCRIPT_DIR/process_watchdog.sh" "$PROC" ;;
	5) bash "$SCRIPT_DIR/bug_report.sh" ;;
	6) echo "Running full diagnostic suite..."
	   bash "$SCRIPT_DIR/generate_sample_logs.sh"
	   bash "$SCRIPT_DIR/log_analyzer.sh"
	   bash "$SCRIPT_DIR/system_health.sh"
	   echo "All reports saved in output/"
	   ls -la output/ ;;
	*) echo "Invalid option." ;;
esac
