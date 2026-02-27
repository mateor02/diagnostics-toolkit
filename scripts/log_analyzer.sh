#!/bin/bash
# Analyzes infotainment logs for issues and generates a summary report

# Accept log file as argument, default to sample logs
LOG_FILE="${1:-sample-logs/infotainment.log}"
REPORT="output/log_report_$(date +%Y%m%d_%H%M%S).txt"

# Exit if log file doesn't exist
if [ ! -f "$LOG_FILE" ]; then
	echo "Error: Log file '$LOG_FILE' not found."
	exit 1
fi

echo "===== INFOTAINMENT LOG ANALYSIS REPORT =====" > "$REPORT"
echo "Generated: $(date)" >> "$REPORT"
echo "Source: $LOG_FILE" >> "$REPORT"
echo "Total entries: $(wc -l < "$LOG_FILE")" >> "$REPORT"
echo "" >> "$REPORT"

# Count entries for each severity level
echo "--- Severity Breakdown ---" >> "$REPORT"
for level in INFO WARN ERROR CRITICAL; do
	COUNT=$(grep -c "\[$level\]" "$LOG_FILE")
	echo "$level: $COUNT" >> "$REPORT"
done
echo "" >> "$REPORT"

# Extract component names from ERROR/CRITICAL lines using Perl regex
# \K resets match start, [^\]]+ captures component name between brackets
# sort | uniq -c | sort -rn: count occurrences and rank by frequency
echo "--- Errors by Component ---" >> "$REPORT"
grep "\[ERROR\]\|\[CRITICAL\]" "$LOG_FILE" | \
	grep -oP '\[ERROR\].*?\[\K[^\]]+|\[CRITICAL\].*?\[\K[^\]]+' | \
	sort | uniq -c | sort -rn >> "$REPORT"
echo "" >> "$REPORT"

# Full detail on critical events for investigation
echo "--- Critical Events --- (Full Details) ---" >> "$REPORT"
grep "\[CRITICAL\]" "$LOG_FILE" >> "$REPORT"
echo "" >> "$REPORT"

# Alternative extraction using awk — split on [ and ], component is field 6
echo "--- Most Active Error Components (Top 5) ---" >> "$REPORT"
grep "\[ERROR\]\|\[CRITICAL\]" "$LOG_FILE" | \
	awk -F'[][]' '{print $6}' | \
	sort | uniq -c | sort -rn | head -5 >> "$REPORT"

echo "Report saved to $REPORT"
cat "$REPORT"
