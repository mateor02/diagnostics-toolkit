#!/bin/bash
#Generates simulated infotainment system logs for testing

# Create a variable to store the file path for easy reuse later
LOG_FILE="sample-logs/infotainment.log"

# > redirect that creates the file (or empties it if it already exists)
> "$LOG_FILE"

# arrays to store components of infotainment system
COMPONENTS=("display-manager" "audio-service" "nav-module" "bluetooth-ctrl" "media-player" "touch-input" "wifi-manager" "system-updater")
# arrays of data that the script will randomly pick
# messages arrays correlate to a certain level (info intentionally written more than other levels for realism)
LEVELS=("INFO" "INFO" "INFO" "INFO" "WARN" "WARN" "ERROR" "CRITICAL")
MESSAGES_INFO=("Service started successfully" "Connection established" "Configuration loaded" "Cache refreshed" "Heartbeat OK" "Render cyle completed")
MESSAGES_WARN=("High memory usage detected" "Response time exceeded threshold" "Retry attempt initiated" "Deprecated API call detected" "Buffer near capacity")
MESSAGES_ERROR=("Failed to connect to service" "Null pointer exception" "Timeout waiting for response" "File not found" "Authentication failed")
MESSAGES_CRITICAL=("System unresponsive" "Kernel panic detected" "Display driver crash" "Out of memory" "Firmware corruption detected")

# $(...) run this command and save the output
# gets time from 2 hrs ago, and +%s converts it to seconds since 1970 (called Unix time - easy for computers to do math with)
START_TIME=$(date -d "2 hours ago" +%s)

# for loop iterating from 1 to 500
# $(seq 1 500) runs seq 1 500 and givess back 1 2 3 4 ... 500 called command substitution
for i in $(seq 1 500); do # do is the start of the loop body

	# $((..)) bash way of doing math, @ included before tells date command to treat this number as Unix time
	# multiply by 14 bc 500 entries * 14 secs is abt 7000 secs which is roughly 2 hrs
	TIMESTAMP=$(date -d "@$((START_TIME + i * 14))" "+%Y-%m-%d %H:%M:%S")

	# # gives the length of the array and @ means all elements, returns 8 since there are 8 components
	# Random is a built in bash variable that gives random number
	# % is modulo, so random % all messages wil give random number between 0 and 7
	COMP=${COMPONENTS[$((RANDOM % ${#COMPONENTS[@]}))]}
	LEVEL=${LEVELS[$((RANDOM % ${#LEVELS[@]}))]}

	# checks what LEVEL is and pickes the matching messages array
	# ;; marks the end of the case
	case $LEVEL in
		INFO) MSG=${MESSAGES_INFO[$((RANDOM % ${#MESSAGES_INFO[@]}))]} ;;
		WARN) MSG=${MESSAGES_WARN[$((RANDOM % ${#MESSAGES_WARN[@]}))]} ;;
		ERROR) MSG=${MESSAGES_ERROR[$((RANDOM % ${#MESSAGES_ERROR[@]}))]} ;;
		CRITICAL) MSG=${MESSAGES_CRITICAL[$((RANDOM % ${#MESSAGES_CRITICAL[@]}))]} ;;

	# case backwards (literally) just closes the block
	esac

	# double >> appends to the end of the file
	# if only one >, you'd only end up with one log entry because each iteration would overwrite the last one
	echo "[$TIMESTAMP] [$LEVEL] [$COMP] $MSG" >> "$LOG_FILE"
done

# confirmation to know that your script finished
echo "Generated 500 log entries in $LOG_FILE"

