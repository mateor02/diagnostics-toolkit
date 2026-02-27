#!/bin/bash
# Monitors a process and alerts if it crashes or exceeds CPU threshold

# Require process name, optional CPU threshold (default 80%) and check interval (default 5s)
PROCESS_NAME="${1:?Usage: $0 <process_name> [cpu_threshold] [check_interval]}"
CPU_THRESHOLD="${2:-80}"
INTERVAL="${3:-5}"
LOG_FILE="output/watchdog_${PROCESS_NAME}_$(date +%Y%m%d).log"

echo "Watching '$PROCESS_NAME' | CPU threshold: ${CPU_THRESHOLD}% | Interval: ${INTERVAL}s"
echo "Logging to $LOG_FILE"
echo "Press Ctrl+C to stop."

# Continuously monitor until manually stopped
while true; do
	TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
	# pgrep -x: find PID by exact process name
	PID=$(pgrep -x "$PROCESS_NAME" | head -1)

	if [ -z "$PID" ]; then
		# Process not found — alert to terminal and log
		echo "[$TIMESTAMP] [ALERT] Process '$PROCESS_NAME' is NOT running!" | tee -a "$LOG_FILE"
	else
		# Get CPU/memory usage for this PID; tr -d removes whitespace
		CPU=$(ps -p "$PID" -o %cpu= | tr -d ' ')
		MEM=$(ps -p "$PID" -o %mem= | tr -d ' ')
		echo "[$TIMESTAMP] [OK] PID=$PID CPU=${CPU}% MEM=${MEM}%" >> "$LOG_FILE"

		# bc -l handles decimal comparison since bash only does integers
		if (( $(echo "$CPU > $CPU_THRESHOLD" | bc -l) )); then
			echo "[$TIMESTAMP] [WARN] High CPU: ${CPU}% exceeds ${CPU_THRESHOLD}% threshold" | tee -a "$LOG_FILE"
		fi
	fi

	sleep "$INTERVAL"
done
