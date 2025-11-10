# Node.js Installer via NVM

A bash script that automates the installation of Node.js using Node Version Manager (NVM) on Linux systems.

## Overview

This script provides an easy way to install and configure Node.js on your system by:
1. Installing required prerequisites (curl, git)
2. Installing NVM (Node Version Manager)
3. Installing Node.js (either LTS or latest version)
4. Setting up default Node.js version
5. Verifying the installation by installing Yarn globally

## Prerequisites

- Linux operating system (tested on Ubuntu/Debian)
- Bash shell
- sudo privileges (for installing system packages)
- Internet connection

## Usage

```bash
# Make the script executable
chmod +x install_nvm_node.sh

# Install LTS version (recommended)
./install_nvm_node.sh --lts

# Install latest version
./install_nvm_node.sh --latest
```

## Options

- `--lts`: Installs the latest Long Term Support (LTS) version of Node.js (recommended for production)
- `--latest`: Installs the latest available version of Node.js (may include experimental features)

## What the Script Does

1. **Prerequisites Installation**: Updates package list and installs `curl` and `git`
2. **NVM Installation**: Downloads and installs NVM from the official repository
3. **Node.js Installation**: Installs the specified Node.js version using NVM
4. **Default Version Setup**: Sets the installed version as the default Node.js version
5. **Verification**: Confirms successful installation by displaying Node.js and npm versions
6. **Global Package Test**: Installs Yarn globally to verify npm functionality

## Post-Installation

After running the script, you may need to:

1. **Restart your terminal** or run:
   ```bash
   source ~/.bashrc
   ```

2. **Verify installation**:
   ```bash
   node --version
   npm --version
   nvm --version
   ```

## Common NVM Commands

After installation, you can use these NVM commands:

```bash
# List installed Node.js versions
nvm ls

# List available Node.js versions
nvm ls-remote

# Install a specific version
nvm install 18.19.0

# Use a specific version
nvm use 18.19.0

# Set default version
nvm alias default 18.19.0

# Install latest LTS
nvm install --lts

# Install latest version
nvm install node
```

## Troubleshooting

### Script Fails with "NVM not found"
- Restart your terminal or run `source ~/.bashrc`
- Check if `~/.nvm` directory exists
- Manually source NVM: `source ~/.nvm/nvm.sh`

### Permission Denied
- Ensure the script is executable: `chmod +x install_nvm_node.sh`
- Run with proper sudo privileges for system package installation

### Network Issues
- Check internet connection
- If behind a proxy, configure proxy settings for curl and npm

## Files Modified

This script modifies the following files:
- `~/.bashrc` or `~/.bash_profile` (adds NVM initialization)
- Creates `~/.nvm/` directory with NVM installation

## Security Note

This script downloads and executes code from external sources:
- NVM installation script from `https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh`

Always review scripts before running them, especially those requiring sudo privileges.

## License

This script is provided as-is for educational and development purposes.