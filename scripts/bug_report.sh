
#!/bin/bash

REPORT_DIR="output/bug-reports"
mkdir -p "$REPORT_DIR"

REPORT_ID="BUG-$(date +%Y%m%d%H%M%S)"
REPORT_FILE="$REPORT_DIR/${REPORT_ID}.md"

echo "=== Firmware Bug Report Generator ==="
echo "Report ID: $REPORT_ID"
echo ""

read -p "Summary (one-line description): " SUMMARY
read -p "Component [display/audio/nav/bluetooth/media/touch/wifi/updater]: " COMPONENT
read -p "Severity [critical/high/medium/low]: " SEVERITY
read -p "Vehicle platform (e.g., Model3-2024): " PLATFORM
read -p "Firmware version: " FW_VERSION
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
\'\'\'
Kernel: $(uname -r)
Uptime: $(uptime -p)
Memory: $(free -h | grep Mem | awk '{print $3 "/" $2}')
Disk: $(df -h / | tail -1 | awk '{print $5 " used"}')
\'\'\'

## Notes
${NOTES:-None}
EOF

echo ""
echo "Bug report saved: $REPORT_FILE"
