#!/usr/bin/env bash
#
# Node.js Installer via NVM
# Usage:
#   ./install_node_nvm.sh [--lts | --latest]
#
# Example:
#   ./install_node_nvm.sh --lts     # Installs LTS version
#   ./install_node_nvm.sh --latest  # Installs latest version

set -e

# --- Colors ---
GREEN="\033[0;32m"
YELLOW="\033[1;33m"
RED="\033[0;31m"
RESET="\033[0m"

# --- Functions ---
function log() {
  echo -e "${GREEN}[INFO]${RESET} $1"
}

function warn() {
  echo -e "${YELLOW}[WARN]${RESET} $1"
}

function error() {
  echo -e "${RED}[ERROR]${RESET} $1" >&2
  exit 1
}

# --- Argument check ---
if [[ "$1" != "--lts" && "$1" != "--latest" ]]; then
  echo "Usage: $0 [--lts | --latest]"
  exit 1
fi

# --- Uninstall existing Node.js and npm ---
log "Checking for existing Node.js and npm installations..."

# Remove system-installed Node.js and npm packages
if dpkg -l | grep -qE "nodejs|npm"; then
  warn "Found system-installed Node.js/npm packages. Removing..."
  sudo apt-get remove -y nodejs npm >/dev/null 2>&1 || true
  sudo apt-get purge -y nodejs npm >/dev/null 2>&1 || true
  sudo apt-get autoremove -y >/dev/null 2>&1 || true
  log "System packages removed."
fi

# Remove NVM-installed Node.js versions
if [ -d "$HOME/.nvm" ]; then
  warn "Found existing NVM installation. Removing all NVM-managed Node.js versions..."
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  
  if command -v nvm &>/dev/null; then
    # Deactivate current node version
    nvm deactivate >/dev/null 2>&1 || true
    
    # Uninstall all node versions
    for version in $(nvm ls --no-colors | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+'); do
      log "Uninstalling Node.js $version..."
      nvm uninstall "$version" >/dev/null 2>&1 || true
    done
  fi
  
  # Remove NVM directory
  log "Removing NVM installation directory..."
  rm -rf "$HOME/.nvm"
  log "NVM removed."
fi

# Remove global npm packages directory (if exists outside NVM)
if [ -d "$HOME/.npm-global" ]; then
  warn "Removing global npm packages directory..."
  rm -rf "$HOME/.npm-global"
fi

# Remove npm cache
if [ -d "$HOME/.npm" ]; then
  warn "Clearing npm cache..."
  rm -rf "$HOME/.npm"
fi

# Remove manually installed Node.js (common locations)
for node_path in /usr/local/bin/node /usr/local/bin/npm /usr/local/bin/npx /usr/bin/node /usr/bin/npm /usr/bin/npx; do
  if [ -f "$node_path" ] || [ -L "$node_path" ]; then
    warn "Removing $node_path..."
    sudo rm -f "$node_path" 2>/dev/null || true
  fi
done

# Remove Node.js libraries
for lib_path in /usr/local/lib/node* /usr/local/include/node*; do
  if [ -e "$lib_path" ]; then
    warn "Removing $lib_path..."
    sudo rm -rf "$lib_path" 2>/dev/null || true
  fi
done

log "Cleanup completed. System is ready for fresh installation."

# --- Install prerequisites ---
log "Installing prerequisites..."

# Clean apt cache and retry update if it fails
if ! sudo apt update -y 2>&1 | grep -v "stable CLI interface"; then
  warn "apt update failed. Cleaning cache and retrying..."
  sudo apt clean
  sudo rm -rf /var/lib/apt/lists/*
  sudo apt update -y 2>&1 | grep -v "stable CLI interface" || warn "apt update had issues, continuing anyway..."
fi

log "Installing required system dependencies..."
# Install curl, git, and essential libraries required by Node.js
sudo apt install -y curl git build-essential libatomic1 2>&1 | grep -v "stable CLI interface" || true

# --- Install NVM ---
if [ ! -d "$HOME/.nvm" ]; then
  log "Installing NVM..."
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash
else
  warn "NVM already installed. Skipping..."
fi

# --- Load NVM into current shell ---
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

if ! command -v nvm &>/dev/null; then
  error "NVM not found after installation. Please reopen your terminal and re-run the script."
fi

log "NVM version: $(nvm --version)"

# --- Install Node.js ---
if [[ "$1" == "--lts" ]]; then
  log "Installing latest LTS version of Node.js..."
  nvm install --lts
  nvm alias default lts/*
else
  log "Installing latest (non-LTS) version of Node.js..."
  nvm install node
  nvm alias default node
fi

# --- Verify Installation ---
log "Verifying installation..."
NODE_VERSION=$(node -v)
NPM_VERSION=$(npm -v)

if [ -z "$NODE_VERSION" ] || [ -z "$NPM_VERSION" ]; then
  error "Node.js or npm installation failed."
fi

log "Node.js installed successfully!"
echo -e "${GREEN}Node.js version:${RESET} $NODE_VERSION"
echo -e "${GREEN}npm version:${RESET} $NPM_VERSION"

# --- Test global npm package install ---
log "Installing Yarn globally to verify npm..."
npm install -g yarn >/dev/null
YARN_VERSION=$(yarn -v)
log "Yarn installed successfully (v${YARN_VERSION})"

# --- Done ---
log "✅ All steps completed successfully!"
