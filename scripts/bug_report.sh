#!/bin/bash
# Interactive bug report generator for firmware QA

REPORT_DIR="output/bug-reports"
mkdir -p "$REPORT_DIR"

# Generate unique report ID using timestamp
REPORT_ID="BUG-$(date +%Y%m%d%H%M%S)"
REPORT_FILE="$REPORT_DIR/${REPORT_ID}.md"

echo "=== Firmware Bug Report Generator ==="
echo "Report ID: $REPORT_ID"
echo ""

# Gather bug report details from user
read -p "Summary (one-line description): " SUMMARY
read -p "Component [display/audio/nav/bluetooth/media/touch/wifi/updater]: " COMPONENT
read -p "Severity [critical/high/medium/low]: " SEVERITY
read -p "Vehicle platform (e.g., Model3-2024): " PLATFORM
read -p "Firmware version: " FW_VERSION

# Collect reproduction steps until user enters empty line
echo "Steps to reproduce (enter each step, empty line to finish):"
STEPS=""
STEP_NUM=1
while true; do
	read -p " Step $STEP_NUM: " STEP
	[ -z "$STEP" ] && break
	STEPS+="$STEP_NUM. $STEP\n"
	((STEP_NUM++))
done

read -p "Expected result: " EXPECTED
read -p "Actual result: " ACTUAL
read -p "Additional notes (optional): " NOTES

# Write report as markdown using heredoc (everything between EOF markers)
# Automatically captures system info alongside the bug report
# free -h | grep Mem | awk '$3/$2': extracts used/total memory (e.g., 1.5Gi/3.8Gi)
# df -h / | tail -1 | awk '$5': extracts disk usage percentage (e.g., 45% used)
cat > "$REPORT_FILE" << EOF
# Bug Report: $REPORT_ID

| Field | Value |
|-------|-------|
| **Summary** | $SUMMARY |
| **Component** | $COMPONENT |
| **Severity** | $SEVERITY |
| **Platform** | $PLATFORM |
| **Firmware** | $FW_VERSION |
| **Date** | $(date) |
| **Reporter** | $(whoami)@$(hostname) |

## Steps to Reproduce
$(echo -e "$STEPS")

## Expected Result
$EXPECTED

## Actual Result
$ACTUAL

## System Snapshot
\`\`\`
Kernel: $(uname -r)
Uptime: $(uptime -p)
Memory: $(free -h | grep Mem | awk '{print $3 "/" $2}')
Disk: $(df -h / | tail -1 | awk '{print $5 " used"}')
\`\`\`

## Notes
${NOTES:-None}
EOF

echo ""
echo "Bug report saved: $REPORT_FILE"

