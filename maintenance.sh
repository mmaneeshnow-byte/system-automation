#!/bin/bash
###############################################################################
# System Maintenance Script
# Author: Maneesh
# Description: Automated system maintenance and cleanup
###############################################################################

set -e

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

# Check if running as root for certain operations
check_root() {
    if [ "$EUID" -ne 0 ]; then
        log_warning "Some operations require root privileges"
        return 1
    fi
    return 0
}

# Clean package cache
clean_package_cache() {
    log_info "Cleaning package cache..."
    
    if check_root; then
        pacman -Sc --noconfirm
        log_success "Package cache cleaned"
    else
        log_warning "Skipping package cache (requires root)"
    fi
}

# Remove orphan packages
remove_orphans() {
    log_info "Removing orphan packages..."
    
    if check_root; then
        pacman -Qtdq | pacman -Rns --noconfirm - 2>/dev/null || true
        log_success "Orphan packages removed"
    else
        log_warning "Skipping orphan removal (requires root)"
    fi
}

# Clean system logs
clean_logs() {
    log_info "Cleaning system logs..."
    
    if check_root; then
        journalctl --vacuum-time=7d
        log_success "System logs cleaned (keeping last 7 days)"
    else
        log_warning "Skipping log cleanup (requires root)"
    fi
}

# Clean temporary files
clean_temp_files() {
    log_info "Cleaning temporary files..."
    
    # Clean /tmp
    if [ -d /tmp ]; then
        sudo rm -rf /tmp/* 2>/dev/null || true
    fi
    
    # Clean user temp files
    rm -rf "$HOME/.cache/tmp" 2>/dev/null || true
    rm -rf "$HOME/.cache/paru" 2>/dev/null || true
    rm -rf "$HOME/.cache/yay" 2>/dev/null || true
    
    log_success "Temporary files cleaned"
}

# Clean browser caches
clean_browser_cache() {
    log_info "Cleaning browser caches..."
    
    # Firefox
    rm -rf "$HOME/.cache/mozilla/firefox"/*/.cache/* 2>/dev/null || true
    
    # Chrome/Chromium
    rm -rf "$HOME/.cache/google-chrome"/* 2>/dev/null || true
    rm -rf "$HOME/.cache/chromium"/* 2>/dev/null || true
    
    log_success "Browser caches cleaned"
}

# Clean application caches
clean_app_cache() {
    log_info "Cleaning application caches..."
    
    # Clean various application caches
    local cache_dirs=(
        "$HOME/.cache/thumbnails"
        "$HOME/.cache/fontconfig"
        "$HOME/.cache/gstreamer-1.0"
        "$HOME/.cache/mesa_shader_cache"
    )
    
    for dir in "${cache_dirs[@]}"; do
        if [ -d "$dir" ]; then
            rm -rf "$dir"/* 2>/dev/null || true
        fi
    done
    
    log_success "Application caches cleaned"
}

# Clean old journal logs
clean_journal_logs() {
    log_info "Cleaning journal logs..."
    
    if check_root; then
        journalctl --vacuum-size=100M
        log_success "Journal logs cleaned (limited to 100MB)"
    else
        log_warning "Skipping journal cleanup (requires root)"
    fi
}

# Update system
update_system() {
    log_info "Updating system packages..."
    
    if check_root; then
        pacman -Syu --noconfirm
        log_success "System updated"
    else
        log_warning "Skipping system update (requires root)"
    fi
}

# Check disk space
check_disk_space() {
    log_info "Checking disk space..."
    
    echo ""
    df -h | grep -E "Filesystem|/$"
    echo ""
}

# Check system health
check_system_health() {
    log_info "Checking system health..."
    
    # Check if critical services are running
    local services=("systemd" "NetworkManager" "sshd")
    
    for service in "${services[@]}"; do
        if systemctl is-active --quiet "$service"; then
            log_success "$service is running"
        else
            log_warning "$service is not running"
        fi
    done
}

# Generate maintenance report
generate_report() {
    log_info "Generating maintenance report..."
    
    local report_file="$HOME/maintenance_report_$(date +%Y%m%d).txt"
    
    {
        echo "=== System Maintenance Report ==="
        echo "Date: $(date)"
        echo "Hostname: $(hostname)"
        echo ""
        echo "=== Disk Usage ==="
        df -h
        echo ""
        echo "=== Memory Usage ==="
        free -h
        echo ""
        echo "=== System Load ==="
        uptime
        echo ""
        echo "=== Last 10 System Messages ==="
        dmesg | tail -n 10
    } > "$report_file"
    
    log_success "Report generated: $report_file"
}

# Main maintenance function
main() {
    log_info "=== System Maintenance Script ==="
    log_info "Starting maintenance at $(date)"
    echo ""
    
    # Ask for confirmation
    read -p "Do you want to proceed with system maintenance? (y/n): " confirm
    
    if [ "$confirm" != "y" ]; then
        log_info "Maintenance cancelled"
        exit 0
    fi
    
    echo ""
    
    # Run maintenance tasks
    check_disk_space
    update_system
    clean_package_cache
    remove_orphans
    clean_logs
    clean_temp_files
    clean_browser_cache
    clean_app_cache
    clean_journal_logs
    check_system_health
    generate_report
    
    echo ""
    log_success "=== Maintenance Completed Successfully ==="
    log_info "Finished at $(date)"
}

# Run main function
main "$@"