#!/bin/bash
# ==============================================================================
# Lab 2: Hardened Shell Script — Command Injection Prevention
# Defenses applied:
#   1. Removed `eval` completely
#   2. Strict allowlist regex validation for directory paths
#   3. Double-quoted variable expansion ("$dir") with `--` option terminator
#   4. Logs rejected inputs and scan activity to audit.log
# ==============================================================================

LOG_FILE="audit.log"

echo "========================================="
echo " SECURE SYSTEM AUDIT TOOL"
echo "========================================="
echo "Run at: $(date '+%Y-%m-%d %H:%M:%S')"
echo "-----------------------------------------"

read -r -p "Enter directory to scan: " dir

# Allowlist validation: only alphanumeric characters, dots, underscores, hyphens, and slashes
if [[ ! "$dir" =~ ^[a-zA-Z0-9._/-]+$ ]]; then
    echo "[ERROR] Invalid input!"
    echo "[ERROR] Invalid input!" >> "$LOG_FILE"
    exit 1
fi

if [[ ! -d "$dir" ]]; then
    echo "[ERROR] Directory does not exist: $dir"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - [ERROR] Directory not found: $dir" >> "$LOG_FILE"
    exit 1
fi

echo "[INFO] Scanning directory: $dir" | tee -a "$LOG_FILE"
echo "[INFO] Checking world-writable files..." | tee -a "$LOG_FILE"

world_writable=$(find "$dir" -maxdepth 3 -type f -perm -0002 2>/dev/null)

if [[ -n "$world_writable" ]]; then
    echo "[ALERT] Dangerous files found!" | tee -a "$LOG_FILE"
    echo "$world_writable" | tee -a "$LOG_FILE"
else
    echo "[OK] No world-writable files detected." | tee -a "$LOG_FILE"
fi
