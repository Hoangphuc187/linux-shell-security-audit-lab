#!/bin/bash
# ==============================================================================
# Lab 3: Secure System Audit & Monitoring Tool (pro_audit.sh)
# Features:
#   - Interactive CLI menu (Scan Directory, View Logs, View Report, Exit)
#   - Strict Regex Allowlist Input Validation (prevents Command Injection)
#   - Severity classification: [HIGH] World-writable, [MEDIUM] Executable, [INFO] Stats
#   - Timestamped activity logging (audit.log) & structured report export (report.txt)
# ==============================================================================

LOG_FILE="audit.log"
REPORT_FILE="report.txt"

RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
GREEN='\033[0;32m'
NC='\033[0m'

print_banner() {
    echo -e "${CYAN}=========================================${NC}"
    echo -e "${CYAN}  SECURE SYSTEM AUDIT & MONITORING TOOL  ${NC}"
    echo -e "${CYAN}=========================================${NC}"
    echo ""
}

scan_directory() {
    read -r -p "Enter directory: " dir

    # Strict allowlist validation to block shell metacharacters (;, |, &, $, `, spaces)
    if [[ ! "$dir" =~ ^[a-zA-Z0-9._/-]+$ ]]; then
        echo -e "${RED}[ERROR] Invalid input!${NC}"
        echo "[ERROR] Invalid input!" >> "$LOG_FILE"
        return 1
    fi

    if [[ ! -d "$dir" ]]; then
        echo -e "${RED}[ERROR] Directory does not exist: $dir${NC}"
        echo "$(date '+%Y-%m-%d %H:%M:%S') - [ERROR] Directory not found: $dir" >> "$LOG_FILE"
        return 1
    fi

    local ts
    ts=$(date '+%Y-%m-%d %H:%M:%S')

    echo -e "${YELLOW}[INFO] Scanning ${dir}...${NC}"
    echo "$ts - Scanning $dir" >> "$LOG_FILE"

    local world_writable executable_files total_files
    world_writable=$(find "$dir" -maxdepth 3 -type f -perm -0002 2>/dev/null)
    executable_files=$(find "$dir" -maxdepth 3 -type f -executable 2>/dev/null)
    total_files=$(find "$dir" -maxdepth 3 -type f 2>/dev/null | wc -l)

    {
        echo "=== SECURITY REPORT ==="
        echo "Generated at: $(date)"
        echo "---------------------------------"
        echo ""
    } > "$REPORT_FILE"

    # [HIGH] World-writable files (e.g., chmod 777 / o+w)
    echo -e "${RED}[HIGH] World-writable files:${NC}"
    if [[ -n "$world_writable" ]]; then
        echo "$world_writable"
        echo "$ts - World-writable files found" >> "$LOG_FILE"
        {
            echo "[HIGH] World-writable files found:"
            echo "$world_writable"
        } >> "$REPORT_FILE"
    else
        echo "None"
        echo "[HIGH] World-writable files found: None" >> "$REPORT_FILE"
    fi

    # [MEDIUM] Executable files
    echo -e "${YELLOW}[MEDIUM] Executable files:${NC}"
    if [[ -n "$executable_files" ]]; then
        echo "$executable_files"
        echo "$ts - Executable files found" >> "$LOG_FILE"
        {
            echo "[MEDIUM] Executable files:"
            echo "$executable_files"
        } >> "$REPORT_FILE"
    else
        echo "None"
        echo "[MEDIUM] Executable files: None" >> "$REPORT_FILE"
    fi

    # [INFO] Summary statistics
    echo -e "${CYAN}[INFO] Total files: $total_files${NC}"
    echo -e "${GREEN}[DONE] Scan complete${NC}"
    {
        echo "[INFO] Total files: $total_files"
        echo "---------------------------------"
    } >> "$REPORT_FILE"
}

view_logs() {
    echo -e "${CYAN}=== LOG FILE ===${NC}"
    if [[ -f "$LOG_FILE" ]]; then
        cat "$LOG_FILE"
    else
        echo "[INFO] No logs recorded yet."
    fi
}

view_report() {
    echo -e "${CYAN}=== REPORT ===${NC}"
    if [[ -f "$REPORT_FILE" ]]; then
        cat "$REPORT_FILE"
    else
        echo "[INFO] No report generated yet. Run option 1 first."
    fi
}

while true; do
    print_banner
    echo "1. Scan Directory"
    echo "2. View Logs"
    echo "3. View Report"
    echo "4. Exit"
    read -r -p "Choose option: " opt

    case "$opt" in
        1)
            scan_directory
            ;;
        2)
            view_logs
            ;;
        3)
            view_report
            ;;
        4)
            echo "Goodbye!"
            exit 0
            ;;
        *)
            echo -e "${RED}[ERROR] Invalid option! Please choose 1-4.${NC}"
            ;;
    esac

    echo ""
    read -r -p "Press Enter to continue..." _
    echo ""
done
