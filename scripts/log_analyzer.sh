#!/bin/bash

# bash value of $1 means the first argument someone passes when they run the script
# :- means if no argument was given, use this default instead
LOG_FILE="${1:-sample-logs/infotainment.log}"

# creating file path for the report
# uses command substitution to put the current date and time in the filename so each report has a unique name
REPORT="output/log_report_$(date +%Y%m%d_%H%M%S).txt"

# checking if the file exists, if not, show error message
# exit 1 is an exit code and tells the system this script failed (for reference, exit 0 means everything went fine)
if [ ! -f "$LOG_FILE" ]; then
	echo "Error: Log file '$LOG_FILE' not found."
	exit 1
fi

echo "===== INFOTAINMENT LOG ANALYSIS REPORT =====" > "$REPORT"
echo "Generated: $(date)" >> "$REPORT"
echo "Source: $LOG_FILE" >> "$REPORT"

# wc -l < $LOG_FILE means word count, lines mode
# counts the number of lines in a file
# < feeds it into the command
echo "Total entries: $(wc -l < "$LOG_FILE")" >> "$REPORT" # >> to append to a file, dont overwrite file with >
echo "" >> "$REPORT"



echo "--- Severity Breakdown ---" >> "$REPORT"

# count how many of each severity level exist in the entire file
# grep is global search for a pattern in a file, -c means dont search for the line but just keep track of the count
# \[\] is needed around level to ensure we are only matching the severity tag [INFO] specifically and not just the word INFO apppearing anywhere in a line
for level in INFO WARN ERROR CRITICAL; do
	COUNT=$(grep -c "\[$level\]" "$LOG_FILE")
	echo "$level: $COUNT" >> "$REPORT"
done

# new line for readability
echo "" >> "$REPORT"


echo "--- Errors by Component ---" >> "$REPORT"

# \| means or in grep
# finds every line that has either [ERROR] or [CRITICAL]
# \ at the end saying that this command continues to the next line (for readability)

        # -o only show the matching part, not the whole line
        # -P enables Perl-style regex which gives us more powerful pattern matching
        # .*? any characters, as few as possible
        # \K forget everything matched so far - so it throws away the [ERROR] part
        # [^\]]+ grab everything until the next ]
        # Example iteration:
        ## [2024-01-15 08:30:00] [ERROR] [bluetooth-crtl] Failed to connect
        ## ^ this regex throws away everything up to the component bracket and pulls out just bluetooth-crtl
        ## in plain english: from those error lines, extract just the component name

	# sort - alphabetizes all the component names so duplicates are next to each other 
        # uniq -c - counts all consectutive duplicates. So if bluetooth-crtl appears 5 times, it becomes 5 bluetooth-crtl
        # sort -rn - sorts again but -r means reverse and -n means numerically. So the component with the most errors shows up first
        # | - pipe, take what the last command produced and hand it to the next command
grep "\[ERROR\]\|\[CRITICAL\]" "$LOG_FILE" | \
	grep -oP '\[ERROR\].*?\[\K[^\]]+|\[CRITICAL\].*?\[\K[^\]]+' | \
	sort | uniq -c | sort -rn >> "$REPORT"
echo "" >> "$REPORT"

echo "--- Critical Events --- (Full Details) ---" >> "$REPORT"
grep "\[CRITICAL\]" "$LOG_FILE" >> "$REPORT"
echo "" >> "$REPORT"


# -F means field separator - tells awk what character to split on
# [][] either ] or [, ] comes before [ because of regex syntax
# curly braces wrap awk action, tells awk to print the 6th field after splitting
# $ in awk is different from bash in that its not referring to a bash variable but rather its saying give me column number X
# all in all, take each line, split it everwhere theres a [ or ], and give me the 6th piece
echo "--- Most Active Error Components (Top 5) ---" >> "$REPORT"
grep "\[ERROR\]\|\[CRITICAL\]" "$LOG_FILE" | \
	awk -F'[][]' '{print $6}' | \
	sort | uniq -c | sort -rn | head -5 >> "$REPORT"

echo "Report saved to $REPORT"
cat "$REPORT"

