#!/usr/bin/env bash
#
# update.sh - Refreshes upstream repositories and incrementally syncs assets
# (skills, agents, plugins, instructions, mcp, canvas, hooks)
#

# Exit immediately if a command exits with a non-zero status
set -e

# ANSI color codes for formatted output
if [ -t 1 ]; then
  GREEN='\033[0;32m'
  RED='\033[0;31m'
  BLUE='\033[0;34m'
  YELLOW='\033[1;33m'
  CYAN='\033[0;36m'
  NC='\033[0m'
else
  GREEN=''
  RED=''
  BLUE=''
  YELLOW=''
  CYAN=''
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

LOCAL_CONFIG="./ai-agent-skills.conf"
GLOBAL_CONFIG="$HOME/.ai-agent-skills.conf"

UPSTREAM_REPOS=()

# Source config if available
if [ -f "$LOCAL_CONFIG" ]; then
  # shellcheck source=/dev/null
  . "$LOCAL_CONFIG"
fi
if [ -f "$GLOBAL_CONFIG" ]; then
  # shellcheck source=/dev/null
  . "$GLOBAL_CONFIG"
fi

# Ensure upstream/ folder exists
UPSTREAM_DIR="upstream"
mkdir -p "$UPSTREAM_DIR"

# Target asset types to traverse and sync locally
ASSET_TYPES=("skills" "agents" "plugins" "instructions" "mcp" "canvas" "hooks")

# Derive directory name from Git URL
get_repo_dest_name() {
  local url="$1"
  local name
  name=$(basename "$url" .git)
  if [ "$name" = "skills" ]; then
    name="anthropic-skills"
  elif [ "$name" = "servers" ]; then
    name="mcp-servers"
  fi
  echo "$name"
}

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

sync_upstream_assets() {
  local repo_name="$1"
  local repo_path="$UPSTREAM_DIR/$repo_name"

  if [ ! -d "$repo_path" ]; then
    return 0
  fi

  log_info "Traversing and syncing assets from '$repo_name'..."

  for asset_type in "${ASSET_TYPES[@]}"; do
    # Search for top-level or nested matching asset folders in upstream repo
    find "$repo_path" -maxdepth 3 -type d -name "$asset_type" 2>/dev/null | while read -r asset_dir; do
      # Avoid matching .git or internal hidden paths
      if [[ "$asset_dir" =~ /\.git ]]; then
        continue
      fi

      local local_target_dir="$asset_type/$repo_name"
      mkdir -p "$local_target_dir"

      log_info "  Syncing $asset_type from '$asset_dir' -> '$local_target_dir'..."

      # Copy asset contents incrementally
      if command -v rsync >/dev/null 2>&1; then
        rsync -av --exclude='.git*' "$asset_dir/" "$local_target_dir/" >/dev/null 2>&1 || true
      else
        cp -u -R "$asset_dir/"* "$local_target_dir/" 2>/dev/null || true
      fi
    done
  done

  # Special handling for MCP repositories (like modelcontextprotocol/servers)
  if [ "$repo_name" = "mcp-servers" ] && [ -d "$repo_path/src" ]; then
    local local_mcp_dir="mcp/$repo_name"
    mkdir -p "$local_mcp_dir"
    log_info "  Syncing MCP reference servers from '$repo_path/src' -> '$local_mcp_dir'..."
    if command -v rsync >/dev/null 2>&1; then
      rsync -av --exclude='.git*' "$repo_path/src/" "$local_mcp_dir/" >/dev/null 2>&1 || true
    else
      cp -u -R "$repo_path/src/"* "$local_mcp_dir/" 2>/dev/null || true
    fi
  fi

  # Purge any nested .git directories or git metadata copied into local asset folders
  find "${ASSET_TYPES[@]}" -type d -name ".git" -exec rm -rf {} + 2>/dev/null || true
  find "${ASSET_TYPES[@]}" -type f -name ".gitmodules" -delete 2>/dev/null || true
}

main() {
  local cli_urls=("$@")
  local target_repos=()

  if [ "${#cli_urls[@]}" -gt 0 ]; then
    target_repos=("${cli_urls[@]}")
  elif [ "${#UPSTREAM_REPOS[@]}" -gt 0 ]; then
    target_repos=("${UPSTREAM_REPOS[@]}")
  else
    target_repos=(
      "https://github.com/anthropics/skills"
      "https://github.com/github/awesome-copilot.git"
    )
  fi

  local has_errors=0

  for url in "${target_repos[@]}"; do
    local dest_name
    dest_name=$(get_repo_dest_name "$url")
    update_repo "$url" "$dest_name" || has_errors=1
    sync_upstream_assets "$dest_name"
    echo ""
  done

  if [ "$has_errors" -eq 0 ]; then
    log_success "All upstream repositories updated and assets synced locally."
    log_info "Local asset categories available in skills/, agents/, plugins/, instructions/, mcp/, canvas/, hooks/."
    log_info "Run './install.sh' to install or './install.sh --skills <name> <cli>' to install specific items."
  else
    log_error "One or more repository updates failed."
    exit 1
  fi
}

main "$@"
