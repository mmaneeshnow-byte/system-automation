# System Automation Scripts

A collection of powerful Bash scripts for automating system administration tasks on Arch Linux and other Linux distributions.

## 🚀 Features

- **Automated System Setup**: Complete system initialization and configuration
- **Intelligent Backup**: Automated backup with compression and retention policies
- **System Maintenance**: Regular cleanup and optimization routines
- **Error Handling**: Robust error checking and logging
- **Cross-platform**: Works on Arch Linux, with adaptations for other distros

## 📁 Scripts Included

### 1. setup.sh - System Setup Automation
Automated system setup script that handles:
- System package updates
- Essential software installation
- Development tools setup
- Git configuration
- AUR helper installation
- Desktop environment setup (optional)
- Shell configuration (Zsh + Oh My Zsh)
- Firewall configuration

### 2. backup.sh - Automated Backup System
Comprehensive backup solution featuring:
- Multiple directory backup
- Compression with tar.gz
- Pattern-based exclusion (node_modules, .git, etc.)
- Backup verification
- Automatic cleanup of old backups
- Configurable retention policies
- Backup logging
- Desktop notifications

### 3. maintenance.sh - System Maintenance
Regular maintenance tasks including:
- Package cache cleanup
- Orphan package removal
- System log cleanup
- Temporary file removal
- Browser cache cleaning
- Application cache cleanup
- System updates
- Disk space monitoring
- System health checks
- Maintenance report generation

## 📋 Requirements

- Linux operating system (Arch Linux recommended)
- Bash shell
- Root/sudo access for some operations
- Basic system utilities (tar, gzip, etc.)

## 🔧 Installation

### Clone the Repository

```bash
git clone https://github.com/mmaneeshnow-byte/system-automation.git
cd system-automation
```

### Make Scripts Executable

```bash
chmod +x setup.sh backup.sh maintenance.sh
```

## 🎯 Usage

### System Setup

```bash
# Run with sudo for full functionality
sudo ./setup.sh
```

The setup script will:
1. Update your system packages
2. Install essential tools and development packages
3. Configure Git with your information
4. Install AUR helper (yay)
5. Optionally install desktop environment
6. Configure Zsh shell
7. Set up firewall
8. Create backup directory

### Automated Backup

```bash
# Run backup
./backup.sh

# The script will:
# - Create timestamped backup
# - Compress with tar.gz
# - Verify backup integrity
# - Clean old backups
# - Send notification
```

**Configuration**: Edit the variables at the top of `backup.sh`:
```bash
BACKUP_DIR="$HOME/backups"
SOURCE_DIRS=("$HOME/Documents" "$HOME/Projects")
RETENTION_DAYS=30
MAX_BACKUPS=10
```

### System Maintenance

```bash
# Run maintenance
sudo ./maintenance.sh

# The script will:
# - Clean package cache
# - Remove orphan packages
# - Clean system logs
# - Remove temporary files
# - Clean caches
# - Update system
# - Generate report
```

## 📊 Backup Configuration

### Source Directories
Edit the `SOURCE_DIRS` array in `backup.sh`:
```bash
SOURCE_DIRS=(
    "$HOME/Documents"
    "$HOME/Projects"
    "$HOME/.config"
    "$HOME/.local/share"
)
```

### Exclusion Patterns
Add patterns to exclude from backups:
```bash
EXCLUDE_PATTERNS=(
    "node_modules"
    ".git"
    "venv"
    "__pycache__"
    "*.pyc"
    ".cache"
)
```

### Retention Policy
Configure backup retention:
```bash
RETENTION_DAYS=30    # Keep backups for 30 days
MAX_BACKUPS=10      # Keep only 10 most recent backups
```

## 🔄 Automation with Cron

### Daily Backup at 2 AM

```bash
# Edit crontab
crontab -e

# Add this line
0 2 * * * /path/to/system-automation/backup.sh >> /path/to/backup.log 2>&1
```

### Weekly Maintenance on Sunday at 3 AM

```bash
# Add to crontab
0 3 * * 0 /path/to/system-automation/maintenance.sh >> /path/to/maintenance.log 2>&1
```

## 📁 Directory Structure

```
system-automation/
├── setup.sh              # System setup script
├── backup.sh             # Backup automation
├── maintenance.sh        # System maintenance
├── README.md             # This file
└── examples/             # Example configurations
```

## 🔍 Troubleshooting

### Permission Denied
```bash
# Make scripts executable
chmod +x *.sh

# Run with sudo if needed
sudo ./setup.sh
```

### Backup Failed
- Check disk space: `df -h`
- Verify source directories exist
- Check backup directory permissions
- Review backup log: `cat ~/backups/backup.log`

### Maintenance Errors
- Run with sudo for full functionality
- Check system logs: `journalctl -xe`
- Verify package manager is working: `pacman -Sy`

## 🛡️ Security Considerations

- Scripts require root access for some operations
- Review scripts before running with sudo
- Backup important data before running setup
- Keep scripts updated with security patches
- Use strong passwords for system accounts

## 📝 Logging

All scripts create detailed logs:

- **Backup logs**: `~/backups/backup.log`
- **Maintenance reports**: `~/maintenance_report_YYYYMMDD.txt`
- **System logs**: `journalctl` for system events

## 🤝 Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

## 👨‍💻 Author

**Maneesh** - [GitHub](https://github.com/mmaneeshnow-byte)

## 🙏 Acknowledgments

- Inspired by various Linux automation tools
- Built with best practices from the Arch Linux community
- Thanks to all contributors and users

## 📞 Support

For issues, questions, or suggestions:
- Open an issue on GitHub
- Check existing documentation
- Review script comments for details

---

**⚠️ Disclaimer**: These scripts are provided as-is. Always review and test them in a safe environment before using on production systems.