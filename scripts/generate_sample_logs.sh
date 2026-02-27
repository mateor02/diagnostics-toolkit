#!/bin/bash
#Generates simulated infotainment system logs for testing

LOG_FILE="sample-logs/infotainment.log"

# > redirect that creates the file (or empties it if it already exists)
> "$LOG_FILE"

COMPONENTS=("display-manager" "audio-service" "nav-module" "bluetooth-ctrl" "media-player" "touch-input" "wifi-manager" "system-updater")
LEVELS=("INFO" "INFO" "INFO" "INFO" "WARN" "WARN" "ERROR" "CRITICAL")
MESSAGES_INFO=("Service started successfully" "Connection established" "Configuration loaded" "Cache refreshed" "Heartbeat OK" "Render cyle completed")
MESSAGES_WARN=("High memory usage detected" "Response time exceeded threshold" "Retry attempt initiated" "Deprecated API call detected" "Buffer near capacity")
MESSAGES_ERROR=("Failed to connect to service" "Null pointer exception" "Timeout waiting for response" "File not found" "Authentication failed")
MESSAGES_CRITICAL=("System unresponsive" "Kernel panic detected" "Display driver crash" "Out of memory" "Firmware corruption detected")

# Gets time from 2 hrs ago, and +%s converts it to seconds since 1970
START_TIME=$(date -d "2 hours ago" +%s)

for i in $(seq 1 500); do

	# @ included before tells date command to treat this number as Unix time
	# Multiply by 14 bc 500 entries * 14 secs is abt 7000 secs which is roughly 2 hrs
	TIMESTAMP=$(date -d "@$((START_TIME + i * 14))" "+%Y-%m-%d %H:%M:%S")

	# Get a random component from componenet list, same for level
	COMP=${COMPONENTS[$((RANDOM % ${#COMPONENTS[@]}))]}
	LEVEL=${LEVELS[$((RANDOM % ${#LEVELS[@]}))]}

	# Checks what LEVEL is and picks the matching messages arrays
	case $LEVEL in
		INFO) MSG=${MESSAGES_INFO[$((RANDOM % ${#MESSAGES_INFO[@]}))]} ;;
		WARN) MSG=${MESSAGES_WARN[$((RANDOM % ${#MESSAGES_WARN[@]}))]} ;;
		ERROR) MSG=${MESSAGES_ERROR[$((RANDOM % ${#MESSAGES_ERROR[@]}))]} ;;
		CRITICAL) MSG=${MESSAGES_CRITICAL[$((RANDOM % ${#MESSAGES_CRITICAL[@]}))]} ;;

	esac

	echo "[$TIMESTAMP] [$LEVEL] [$COMP] $MSG" >> "$LOG_FILE"
done

echo "Generated 500 log entries in $LOG_FILE"

