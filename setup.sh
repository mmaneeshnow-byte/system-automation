#!/bin/bash
###############################################################################
# System Setup Automation Script
# Author: Maneesh
# Description: Automated system setup for Arch Linux
###############################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
check_root() {
    if [ "$EUID" -ne 0 ]; then
        log_error "Please run as root"
        exit 1
    fi
}

# Update system
update_system() {
    log_info "Updating system packages..."
    pacman -Syu --noconfirm
    log_success "System updated successfully"
}

# Install essential packages
install_essentials() {
    log_info "Installing essential packages..."
    
    local essentials=(
        "base-devel"
        "git"
        "vim"
        "neovim"
        "curl"
        "wget"
        "htop"
        "tree"
        "ripgrep"
        "fd"
        "bat"
        "exa"
        "zsh"
        "tmux"
        "fzf"
        "unzip"
        "zip"
        "p7zip"
    )
    
    for package in "${essentials[@]}"; do
        if ! pacman -Q "$package" &> /dev/null; then
            log_info "Installing $package..."
            pacman -S --noconfirm "$package"
        else
            log_warning "$package is already installed"
        fi
    done
    
    log_success "Essential packages installed"
}

# Install development tools
install_dev_tools() {
    log_info "Installing development tools..."
    
    local dev_tools=(
        "python"
        "python-pip"
        "nodejs"
        "npm"
        "docker"
        "docker-compose"
        "gcc"
        "make"
        "cmake"
        "rust"
        "go"
    )
    
    for tool in "${dev_tools[@]}"; do
        if ! pacman -Q "$tool" &> /dev/null; then
            log_info "Installing $tool..."
            pacman -S --noconfirm "$tool"
        else
            log_warning "$tool is already installed"
        fi
    done
    
    log_success "Development tools installed"
}

# Configure Git
configure_git() {
    log_info "Configuring Git..."
    
    if [ -z "$(git config --global user.name)" ]; then
        read -p "Enter your Git username: " git_username
        git config --global user.name "$git_username"
    fi
    
    if [ -z "$(git config --global user.email)" ]; then
        read -p "Enter your Git email: " git_email
        git config --global user.email "$git_email"
    fi
    
    # Set default branch to main
    git config --global init.defaultBranch main
    
    # Enable color output
    git config --global color.ui true
    
    log_success "Git configured successfully"
}

# Install AUR helper (yay)
install_aur_helper() {
    log_info "Installing AUR helper (yay)..."
    
    if command -v yay &> /dev/null; then
        log_warning "yay is already installed"
        return
    fi
    
    # Install yay from AUR
    cd /tmp
    git clone https://aur.archlinux.org/yay.git
    cd yay
    makepkg -si --noconfirm
    
    cd ..
    rm -rf yay
    
    log_success "AUR helper installed successfully"
}

# Install desktop environment (optional)
install_desktop() {
    read -p "Do you want to install a desktop environment? (y/n): " install_de
    
    if [ "$install_de" = "y" ]; then
        log_info "Installing Hyprland and Waybar..."
        
        # Install Hyprland
        pacman -S --noconfirm hyprland waybar rofi wofi dunst
        
        # Install terminal emulators
        pacman -S --noconfirm alacritty kitty
        
        # Install fonts
        pacman -S --noconfirm ttf-jetbrains-mono ttf-nerd-fonts-symbols
        
        log_success "Desktop environment installed"
    fi
}

# Configure shell
configure_shell() {
    log_info "Configuring shell..."
    
    # Install Oh My Zsh
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        log_info "Installing Oh My Zsh..."
        sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    fi
    
    # Change default shell to zsh
    chsh -s $(which zsh)
    
    log_success "Shell configured successfully"
}

# Setup firewall
setup_firewall() {
    log_info "Setting up firewall..."
    
    if ! pacman -Q ufw &> /dev/null; then
        pacman -S --noconfirm ufw
    fi
    
    # Enable UFW
    ufw enable
    ufw default deny incoming
    ufw default allow outgoing
    
    log_success "Firewall configured"
}

# Create backup directory
create_backup_dir() {
    log_info "Creating backup directory..."
    
    local backup_dir="$HOME/backups"
    mkdir -p "$backup_dir"
    
    log_success "Backup directory created at $backup_dir"
}

# Main setup function
main() {
    log_info "Starting system setup..."
    log_info "This script will set up your Arch Linux system"
    echo ""
    
    # Check if running as root
    check_root
    
    # Run setup steps
    update_system
    install_essentials
    install_dev_tools
    configure_git
    install_aur_helper
    install_desktop
    configure_shell
    setup_firewall
    create_backup_dir
    
    echo ""
    log_success "System setup completed successfully!"
    log_info "Please log out and log back in for all changes to take effect"
}

# Run main function
main