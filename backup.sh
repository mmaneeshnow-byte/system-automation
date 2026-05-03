#!/bin/bash
###############################################################################
# Automated Backup Script
# Author: Maneesh
# Description: Automated backup system with compression and scheduling
###############################################################################

set -e

# Configuration
BACKUP_DIR="$HOME/backups"
SOURCE_DIRS=(
    "$HOME/Documents"
    "$HOME/Projects"
    "$HOME/.config"
    "$HOME/.local/share"
)
EXCLUDE_PATTERNS=(
    "node_modules"
    ".git"
    "venv"
    "__pycache__"
    "*.pyc"
    ".cache"
    "tmp"
    "temp"
)
RETENTION_DAYS=30
MAX_BACKUPS=10

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Logging
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Create backup directory
create_backup_dir() {
    log_info "Creating backup directory..."
    mkdir -p "$BACKUP_DIR"
    log_success "Backup directory created"
}

# Generate backup filename
generate_filename() {
    local timestamp=$(date +"%Y%m%d_%H%M%S")
    local hostname=$(hostname)
    echo "backup_${hostname}_${timestamp}.tar.gz"
}

# Create exclude arguments for tar
create_exclude_args() {
    local exclude_args=""
    for pattern in "${EXCLUDE_PATTERNS[@]}"; do
        exclude_args="$exclude_args --exclude=$pattern"
    done
    echo "$exclude_args"
}

# Perform backup
perform_backup() {
    log_info "Starting backup process..."
    
    local backup_file="$BACKUP_DIR/$(generate_filename)"
    local exclude_args=$(create_exclude_args)
    
    log_info "Creating backup: $backup_file"
    
    # Create tar archive with compression
    tar -czf "$backup_file" \
        $exclude_args \
        "${SOURCE_DIRS[@]}" 2>/dev/null || {
        log_error "Backup creation failed"
        return 1
    }
    
    # Get file size
    local size=$(du -h "$backup_file" | cut -f1)
    
    log_success "Backup created successfully ($size)"
    echo "$backup_file"
}

# Verify backup
verify_backup() {
    local backup_file="$1"
    
    log_info "Verifying backup integrity..."
    
    if tar -tzf "$backup_file" > /dev/null 2>&1; then
        log_success "Backup verification passed"
        return 0
    else
        log_error "Backup verification failed"
        return 1
    fi
}

# Clean old backups
clean_old_backups() {
    log_info "Cleaning old backups..."
    
    # Find and remove backups older than RETENTION_DAYS
    find "$BACKUP_DIR" -name "backup_*.tar.gz" -mtime +$RETENTION_DAYS -delete
    
    # Keep only MAX_BACKUPS most recent backups
    local backup_count=$(ls -1 "$BACKUP_DIR"/backup_*.tar.gz 2>/dev/null | wc -l)
    
    if [ $backup_count -gt $MAX_BACKUPS ]; then
        log_info "Removing excess backups (keeping $MAX_BACKUPS most recent)..."
        ls -t "$BACKUP_DIR"/backup_*.tar.gz | tail -n +$((MAX_BACKUPS + 1)) | xargs rm -f
    fi
    
    log_success "Old backups cleaned"
}

# Create backup log
create_log() {
    local backup_file="$1"
    local status="$2"
    local log_file="$BACKUP_DIR/backup.log"
    
    local timestamp=$(date +"%Y-%m-%d %H:%M:%S")
    local size=$(du -h "$backup_file" | cut -f1)
    
    echo "[$timestamp] Backup: $backup_file | Size: $size | Status: $status" >> "$log_file"
}

# Send notification (optional)
send_notification() {
    local status="$1"
    local message="$2"
    
    if command -v notify-send &> /dev/null; then
        if [ "$status" = "success" ]; then
            notify-send "Backup Complete" "$message" -i dialog-information
        else
            notify-send "Backup Failed" "$message" -i dialog-error
        fi
    fi
}

# Main backup function
main() {
    log_info "=== Automated Backup System ==="
    log_info "Starting backup at $(date)"
    echo ""
    
    # Create backup directory
    create_backup_dir
    
    # Perform backup
    local backup_file
    backup_file=$(perform_backup)
    
    if [ $? -eq 0 ]; then
        # Verify backup
        if verify_backup "$backup_file"; then
            log_success "Backup completed successfully"
            create_log "$backup_file" "SUCCESS"
            send_notification "success" "Backup completed successfully"
            
            # Clean old backups
            clean_old_backups
        else
            log_error "Backup verification failed"
            create_log "$backup_file" "FAILED"
            send_notification "error" "Backup verification failed"
            exit 1
        fi
    else
        log_error "Backup creation failed"
        create_log "$backup_file" "FAILED"
        send_notification "error" "Backup creation failed"
        exit 1
    fi
    
    echo ""
    log_info "Backup process completed at $(date)"
    log_info "Backup file: $backup_file"
}

# Run main function
main "$@"