#!/bin/bash

# 1:? means use the first argument or crash the script and show this error message
# $0 means the scripts own name

# $2 is the second argument, if you dont provide one it defaults to 80 (threshold is 80% CPU usage - if the process goes above that, the script alerts you

# $3 third argument, defaults to 5 seconds between checks
PROCESS_NAME="${1:?Usge: $0 <process_name> [cpu_threshold] [check_interval]}"
CPU_THRESHOLD="${2:-80}"
INTERVAL="${3:-5}"
LOG_FILE="output/watchdog_${PROCESS_NAME}_$(date +%Y%m%d).log"

echo "Watching '$PROCESS_NAME' | CPU threshold: ${CPU_THRESHOLD}% | Interval: ${INTERVAL}s"
echo "Logging to $LOG_FILE"
echo "Press Ctrl+C to stop."

# while true is an infinite loop unless you press Ctrl + C to stop it (ideal of watchdog - monitor continuously)
# pgrep - process grep, searches for running processes by name and returns their PID (process ID: number that Linux assigns to every running process)
# -x means exact match
# head -1 grabs just the first PID in case there are multiple instances running
	# if block: -z: is this string empty? so if statement saying, if PID is empty (pgrep found nothing), tee -a prints to terminal and appends to log file
	# else: ps -p $PID show info about this specific process ID
		# -o %cpu= only output the CPU percentage. The = removes the column header
		# tr means translate, -d means delete, so tr -d [argument] means delete all argument from output.
	# last if statement checks if CPU usage exceeds threshold
	# bc -l is a calculator program (bc is basic calculator, -l loads the math library), bash can't do decimal comparasions natively
# sleep interval pauses for 5 seconds (or set interval) before looping again 
while true; do
	TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
	PID=$(pgrep -x "$PROCESS_NAME" | head -1)

	if [ -z "$PID" ]; then
		echo "[$TIMESTAMP] [ALERT] Process '$PROCESS_NAME' is NOT running!" | tee -a "$LOG_FILE"
	else
		CPU=$(ps -p "$PID" -o %cpu= | tr -d ' ')
		MEM=$(ps -p "$PID" -o %mem= | tr -d ' ')
		echo "[$TIMESTAMP] [OK] PID=$PID CPU=${CPU}% MEM=${MEM}%" >> "$LOG_FILE"

		if (( $(echo "$CPU > $CPU_THRESHOLD" | bc -l) )); then
			echo "[$TIMESTAMP] [WARN] High CPU: ${CPU}% exceeds ${CPU_THRESHOLD}% threshold" |tee -a "$LOG_FILE"
		fi
	fi

	sleep "$INTERVAL"
done
