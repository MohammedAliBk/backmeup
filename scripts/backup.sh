#!/bin/bash
set -euo pipefail

# ============================================================
#  PATHS & PROJECT STRUCTURE
# ============================================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CONFIG_FILE="$PROJECT_ROOT/config/backup.conf"
log_dir="$PROJECT_ROOT/logs"

# ============================================================
#  LOAD CONFIG
# ============================================================
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "[ERROR] Config file not found: $CONFIG_FILE"
    echo "Please copy config/backup.conf.example to config/backup.conf and edit it."
    exit 1
fi
source "$CONFIG_FILE"

# ============================================================
#  DYNAMIC VARIABLES
# ============================================================
host=$(hostname -s)
time_stamp=$(date +"%y-%m-%d_at%H-%M")
backup_name="${backup_type}_${local_target_directory}_${host}_${time_stamp}.tar.gz"
log_file="$log_dir/backup_${time_stamp}.log"


# ============================================================
#  FUNCTIONS
# ============================================================
check_log_directory(){
    if [[ ! -d "$log_dir" ]]; then
        mkdir -p "$log_dir"
        echo -e "${YELLOW}[INFO] Logs dir created: $log_dir${NC}"
    fi
}

check_local_path(){
    if [[ ! -d "$local_path" ]]; then
        mkdir -p "$local_path"
        echo -e "${YELLOW}[INFO] Local path created: $local_path${NC}"
    fi
}

archive_zip_backup(){
    echo -e "${BLUE}[INFO] Creating backup: $backup_name${NC}"
    sudo tar -czf "$local_path/$backup_name" "$local_target_name" \
    2> >(grep -v "Removing leading" >&2) || {
        echo -e "${RED}[ERROR] Failed to create backup${NC}"; exit 1; }
    echo -e "${GREEN}[SUCCESS] Backup archive created: $backup_name${NC}"
}

host_is_up(){
    ping -c 2 "$remote_ip" &> /dev/null || {
        echo -e "${RED}[ERROR] Server $remote_ip unreachable${NC}"; exit 1; }
    echo -e "${GREEN}[SUCCESS] Server $remote_ip is reachable${NC}"
}

check_remote_path(){
    ssh "$remote_user@$remote_ip" "mkdir -p $remote_target" || {
        echo -e "${RED}[ERROR] Remote path creation failed${NC}"; exit 1; }
    echo -e "${GREEN}[SUCCESS] Remote path verified: $remote_target${NC}"
}

transfer_backup(){
    rsync -avzh --progress "$local_path/$backup_name" \
    "$remote_user@$remote_ip:$remote_target" || {
        echo -e "${RED}[ERROR] Transfer failed${NC}"; exit 1; }
    echo -e "${GREEN}[SUCCESS] Backup transferred successfully to remote server${NC}"
}

# ============================================================
#  MAIN FLOW
# ============================================================

check_log_directory

exec > >(tee -a "$log_file") 2>&1
trap 'echo -e "\n${BLUE}A complete log of this run can be found in: ${NC}$log_file"' EXIT

echo -e "${BLUE}==== BACKUP STARTED ====${NC}"
check_local_path
archive_zip_backup
host_is_up
check_remote_path
transfer_backup
echo -e "${BLUE}==== BACKUP DONE ====${NC}"

