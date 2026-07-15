#!/usr/bin/env bash
#
# update.sh - Refreshes upstream skill repositories
#
# Clones or pulls remote upstream repositories to local 'upstream/' folder.
# Does not copy them to active CLI installations automatically.

# Exit immediately if a command exits with a non-zero status
set -e

# ANSI color codes for formatted output
if [ -t 1 ]; then
  GREEN='\033[0;32m'
  RED='\033[0;31m'
  BLUE='\033[0;34m'
  YELLOW='\033[1;33m'
  NC='\033[0m'
else
  GREEN=''
  RED=''
  BLUE=''
  YELLOW=''
  NC=''
fi

# Log helper functions
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Pre-checks: Ensure git is installed
if ! command -v git >/dev/null 2>&1; then
  log_error "git is not installed. Please install git and try again."
  exit 1
fi

# Ensure upstream/ folder exists
UPSTREAM_DIR="upstream"
mkdir -p "$UPSTREAM_DIR"

update_repo() {
  local repo_url="$1"
  local dest_name="$2"
  local dest_path="$UPSTREAM_DIR/$dest_name"

  log_info "Updating repository '$dest_name' from $repo_url..."

  if [ -d "$dest_path/.git" ]; then
    log_info "Directory '$dest_path' already exists. Performing git pull..."
    if git -C "$dest_path" pull; then
      log_success "Successfully pulled updates for $dest_name."
    else
      log_error "Failed to pull updates for $dest_name."
      return 1
    fi
  else
    log_info "Cloning $repo_url into '$dest_path'..."
    if git clone "$repo_url" "$dest_path"; then
      log_success "Successfully cloned $dest_name."
    else
      log_error "Failed to clone $repo_url."
      return 1
    fi
  fi
}

main() {
  local has_errors=0

  update_repo "https://github.com/anthropics/skills" "anthropic-skills" || has_errors=1
  echo ""
  update_repo "https://github.com/github/awesome-copilot" "awesome-copilot" || has_errors=1
  echo ""

  if [ "$has_errors" -eq 0 ]; then
    log_success "All upstream repositories successfully updated."
    log_info "To install these updated skills, copy/link them to skills/ or reference them in manifest.yaml and run ./install.sh"
  else
    log_error "One or more upstream repository updates failed."
    exit 1
  fi
}

main
