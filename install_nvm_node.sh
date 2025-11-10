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

# --- Install prerequisites ---
log "Installing prerequisites..."
sudo apt update -y >/dev/null
sudo apt install -y curl git >/dev/null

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
