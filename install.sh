#!/usr/bin/env bash
#
# install.sh - Personal distribution installer for AI Agent Skills & Agent Profiles
#
# Clones and installs curated skill folders and agent profiles to various CLI directories.
# Supports interactive mode, CLI flags, dry-runs, and status reporting.

# Exit immediately if a command exits with a non-zero status
set -e

# Setup ANSI color codes for rich console formatting
if [ -t 1 ]; then
  GREEN='\033[0;32m'
  RED='\033[0;31m'
  BLUE='\033[0;34m'
  YELLOW='\033[1;33m'
  CYAN='\033[0;36m'
  NC='\033[0m' # No Color
  CHECK_MARK="${GREEN}✓${NC}"
  CROSS_MARK="${RED}✗${NC}"
else
  GREEN=''
  RED=''
  BLUE=''
  YELLOW=''
  CYAN=''
  NC=''
  CHECK_MARK="✓"
  CROSS_MARK="✗"
fi

# Config file locations
CONFIG_FILE="$HOME/.ai-agent-skills.conf"
LOCAL_CONFIG="./ai-agent-skills.conf"
MANIFEST_FILE="./manifest.yaml"

# Initialize config variables to empty strings (avoids unbound variable issues)
CLAUDE_PATH=""
COPILOT_PATH=""
AGY_PATH=""
GEMINI_PATH=""
CODEX_PATH=""
OPENCODE_PATH=""

CLAUDE_SKILLS_PATH=""
COPILOT_SKILLS_PATH=""
AGY_SKILLS_PATH=""
GEMINI_SKILLS_PATH=""
CODEX_SKILLS_PATH=""
OPENCODE_SKILLS_PATH=""

CLAUDE_AGENTS_PATH=""
COPILOT_AGENTS_PATH=""
AGY_AGENTS_PATH=""
GEMINI_AGENTS_PATH=""
CODEX_AGENTS_PATH=""
OPENCODE_AGENTS_PATH=""

# Source configurations if they exist
if [ -f "$LOCAL_CONFIG" ]; then
  # shellcheck source=/dev/null
  . "$LOCAL_CONFIG"
fi
if [ -f "$CONFIG_FILE" ]; then
  # shellcheck source=/dev/null
  . "$CONFIG_FILE"
fi

# Get the human-readable display name for a CLI
get_cli_name() {
  case "$1" in
    claude) echo "Claude Code" ;;
    copilot) echo "GitHub Copilot" ;;
    agy) echo "AGY CLI" ;;
    gemini) echo "Gemini CLI" ;;
    codex) echo "Codex CLI" ;;
    opencode) echo "OpenCode" ;;
    *) echo "Unknown CLI" ;;
  esac
}

# Resolve target path for skills (prefers config variables over defaults)
get_cli_skills_path() {
  local cli="$1"
  local val=""
  case "$cli" in
    claude) val="${CLAUDE_SKILLS_PATH:-$CLAUDE_PATH}" ;;
    copilot) val="${COPILOT_SKILLS_PATH:-$COPILOT_PATH}" ;;
    agy) val="${AGY_SKILLS_PATH:-$AGY_PATH}" ;;
    gemini) val="${GEMINI_SKILLS_PATH:-$GEMINI_PATH}" ;;
    codex) val="${CODEX_SKILLS_PATH:-$CODEX_PATH}" ;;
    opencode) val="${OPENCODE_SKILLS_PATH:-$OPENCODE_PATH}" ;;
  esac

  if [ -n "$val" ]; then
    echo "$val"
  else
    # Defaults
    case "$cli" in
      claude) echo "~/.claude/skills" ;;
      copilot) echo "~/.copilot/skills" ;;
      agy) echo "~/.agents/skills" ;;
      *) echo "" ;;
    esac
  fi
}

# Resolve target path for agents (prefers config variables over defaults)
get_cli_agents_path() {
  local cli="$1"
  local val=""
  case "$cli" in
    claude) val="$CLAUDE_AGENTS_PATH" ;;
    copilot) val="$COPILOT_AGENTS_PATH" ;;
    agy) val="$AGY_AGENTS_PATH" ;;
    gemini) val="$GEMINI_AGENTS_PATH" ;;
    codex) val="$CODEX_AGENTS_PATH" ;;
    opencode) val="$OPENCODE_AGENTS_PATH" ;;
  esac

  if [ -n "$val" ]; then
    echo "$val"
  else
    # Defaults
    case "$cli" in
      claude) echo "~/.claude/agents" ;;
      copilot) echo "~/.copilot/agents" ;;
      agy) echo "~/.agents/agents" ;;
      *) echo "" ;;
    esac
  fi
}

# Helper to expand standard tilde (~) to absolute $HOME path
expand_path() {
  local p="$1"
  p=$(echo "$p" | sed "s|^~|$HOME|")
  echo "$p"
}

# Check if a CLI has skills or agents installed or if its executable is in the PATH
check_cli_installed() {
  local cli="$1"

  # Check skills
  local s_path
  s_path=$(get_cli_skills_path "$cli")
  s_path=$(expand_path "$s_path")
  if [ -n "$s_path" ] && [ -d "$s_path" ] && [ -n "$(ls -A "$s_path" 2>/dev/null)" ]; then
    return 0
  fi

  # Check agents
  local a_path
  a_path=$(get_cli_agents_path "$cli")
  a_path=$(expand_path "$a_path")
  if [ -n "$a_path" ] && [ -d "$a_path" ] && [ -n "$(ls -A "$a_path" 2>/dev/null)" ]; then
    return 0
  fi

  # Check executable in PATH
  case "$cli" in
    claude) command -v claude >/dev/null 2>&1 || command -v claude-code >/dev/null 2>&1 ;;
    copilot) command -v copilot >/dev/null 2>&1 || command -v gh-copilot >/dev/null 2>&1 ;;
    agy) command -v agy >/dev/null 2>&1 ;;
    gemini) command -v gemini >/dev/null 2>&1 || command -v gemini-cli >/dev/null 2>&1 ;;
    codex) command -v codex >/dev/null 2>&1 ;;
    opencode) command -v opencode >/dev/null 2>&1 ;;
    *) return 1 ;;
  esac
}

# Prompts for paths when they are unknown, and offers to save them to the config file
resolve_and_verify_path() {
  local cli="$1"
  local type="$2" # "skills" or "agents"
  local path
  
  if [ "$type" = "skills" ]; then
    path=$(get_cli_skills_path "$cli")
  else
    path=$(get_cli_agents_path "$cli")
  fi

  # If path is unknown, prompt the user interactively
  if [ -z "$path" ] || [ "$path" = "UNKNOWN" ]; then
    if [ ! -t 0 ]; then
      echo -e "${RED}Error: Path for $(get_cli_name "$cli") $type is unknown and stdin is not a TTY. Cannot prompt.${NC}" >&2
      exit 1
    fi

    echo -e "${YELLOW}Path for $(get_cli_name "$cli") $type is unknown.${NC}"
    while [ -z "$path" ] || [ "$path" = "UNKNOWN" ]; do
      read -p "Please enter the $type installation directory for $(get_cli_name "$cli"): " path
      if [ -z "$path" ]; then
        echo -e "${RED}Path cannot be empty. Please enter a valid path.${NC}"
      fi
    done

    # Offer to save the path to the config file
    echo -e "Would you like to save this path to your config file ($CONFIG_FILE)?"
    read -p "[y/N]: " save_choice
    case "$save_choice" in
      [yY]*)
        touch "$CONFIG_FILE"
        local var_name
        var_name=$(echo "$cli" | tr '[:lower:]' '[:upper:]' | sed 's/-/_/g')_$(echo "$type" | tr '[:lower:]' '[:upper:]')_PATH
        # Filter existing var mapping to prevent duplicates
        grep -v "^export $var_name=" "$CONFIG_FILE" > "$CONFIG_FILE.tmp" 2>/dev/null || true
        echo "export $var_name=\"$path\"" >> "$CONFIG_FILE.tmp"
        mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
        echo -e "${GREEN}Saved $var_name to $CONFIG_FILE${NC}"
        # Set in current context
        eval "$var_name=\"$path\""
        ;;
    esac
  fi

  echo "$path"
}

# Parses a specific section (e.g. skills or agents) out of manifest.yaml ignoring comments
parse_manifest_section() {
  local section="$1"
  if [ ! -f "$MANIFEST_FILE" ]; then
    echo -e "${RED}Error: Manifest file '$MANIFEST_FILE' not found.${NC}" >&2
    return 1
  fi
  # POSIX-compliant awk block reader to parse only elements of the selected section
  awk -v sec="^$section:" '
    $0 ~ sec { in_sec = 1; next }
    in_sec && /^[a-zA-Z]/ { in_sec = 0 }
    in_sec && /^[[:space:]]*-/ {
      sub(/^[[:space:]]*-*[[:space:]]*/, "");
      sub(/[[:space:]]*#.*/, "");
      if ($0 != "") print $0
    }
  ' "$MANIFEST_FILE"
}

# Display program usage
show_help() {
  echo -e "AI Agent Skills & Agent Profiles Distribution Installer"
  echo -e "Usage: $0 [options] [CLIs...]"
  echo -e ""
  echo -e "Options:"
  echo -e "  -a, --all        Install skills & agents for all supported CLIs"
  echo -e "  -f, --force      Overwrite existing assets at destinations without confirmation"
  echo -e "  -d, --dry-run    Preview installation without copying files"
  echo -e "  -l, --list       List supported CLIs and their installation status"
  echo -e "  -s, --status     Show detailed installation status of configured CLIs"
  echo -e "  -h, --help       Show this help message"
  echo -e ""
  echo -e "CLIs:"
  echo -e "  claude           Claude Code (~/.claude/skills | ~/.claude/agents)"
  echo -e "  copilot          GitHub Copilot (~/.copilot/skills | ~/.copilot/agents)"
  echo -e "  agy              AGY CLI (~/.agents/skills | ~/.agents/agents)"
  echo -e "  gemini           Gemini CLI (path prompt / custom)"
  echo -e "  codex            Codex CLI (path prompt / custom)"
  echo -e "  opencode         OpenCode (path prompt / custom)"
  echo -e ""
  echo -e "If no CLI is provided, the script runs in interactive mode."
}

# List status of all CLIs
list_clis() {
  echo -e "${CYAN}Installed CLIs${NC}"
  echo -e ""
  local clis="claude copilot agy gemini codex opencode"
  for cli in $clis; do
    local name
    name=$(get_cli_name "$cli")
    if check_cli_installed "$cli"; then
      echo -e "  ${CHECK_MARK} $name"
    else
      echo -e "  ${CROSS_MARK} $name"
    fi
  done
}

# Show detailed status for a CLI
show_cli_status() {
  local cli="$1"
  local name
  name=$(get_cli_name "$cli")
  
  local s_path
  s_path=$(get_cli_skills_path "$cli")
  local s_expanded
  s_expanded=$(expand_path "$s_path")

  local a_path
  a_path=$(get_cli_agents_path "$cli")
  local a_expanded
  a_expanded=$(expand_path "$a_path")

  echo -e "${CYAN}${name}${NC}"

  # Skills status
  echo "Skills Destination:"
  if [ -n "$s_path" ]; then
    echo "  $s_path"
  else
    echo "  [Unknown - path not configured]"
  fi
  local s_count=0
  if [ -d "$s_expanded" ]; then
    s_count=$(find "$s_expanded" -name "SKILL.md" 2>/dev/null | wc -l | tr -d ' ')
  fi
  echo "Skills Installed:"
  echo "  $s_count"
  echo ""

  # Agents status
  echo "Agents Destination:"
  if [ -n "$a_path" ]; then
    echo "  $a_path"
  else
    echo "  [Unknown - path not configured]"
  fi
  local a_count=0
  if [ -d "$a_expanded" ]; then
    a_count=$(find "$a_expanded" -name "instructions.md" 2>/dev/null | wc -l | tr -d ' ')
  fi
  echo "Agents Installed:"
  echo "  $a_count"
  echo ""

  # Find last update date
  local last_updated="Never"
  if [ -f "$s_expanded/.last_installed" ]; then
    last_updated=$(cat "$s_expanded/.last_installed")
  fi
  if [ -f "$a_expanded/.last_installed" ]; then
    local a_last
    a_last=$(cat "$a_expanded/.last_installed")
    if [ "$last_updated" = "Never" ]; then
      last_updated="$a_last"
    else
      if [ "$a_last" \> "$last_updated" ]; then
        last_updated="$a_last"
      fi
    fi
  fi
  echo "Last Updated:"
  echo "  $last_updated"
  echo "----------------------------------------"
}

# Interactive selection menu for CLI choices
interactive_menu() {
  echo -e "${CYAN}=== AI Agent Skills & Agents Installer ===${NC}"
  echo "Which CLI(s) do you want to install skills & agents for?"
  echo ""
  echo "1) Claude Code"
  echo "2) GitHub Copilot"
  echo "3) AGY CLI"
  echo "4) Gemini CLI"
  echo "5) Codex CLI"
  echo "6) OpenCode"
  echo "7) All CLIs"
  echo ""

  local selection=""
  read -p "Select numbers separated by commas (e.g. 1,3): " selection
  selection=$(echo "$selection" | tr -d ' ')

  if [ -z "$selection" ]; then
    echo -e "${RED}No selection made. Exiting.${NC}"
    exit 1
  fi

  IFS=','
  for opt in $selection; do
    case "$opt" in
      1) add_to_selected "claude" ;;
      2) add_to_selected "copilot" ;;
      3) add_to_selected "agy" ;;
      4) add_to_selected "gemini" ;;
      5) add_to_selected "codex" ;;
      6) add_to_selected "opencode" ;;
      7)
        SELECTED_CLIS="claude copilot agy gemini codex opencode"
        break
        ;;
      *)
        echo -e "${YELLOW}Warning: Invalid option '$opt' ignored.${NC}"
        ;;
    esac
  done
  unset IFS
}

# Append a CLI to the active selection list without duplicates
add_to_selected() {
  local cli="$1"
  case " $SELECTED_CLIS " in
    *" $cli "*) ;;
    *) SELECTED_CLIS="$SELECTED_CLIS $cli" ;;
  esac
}

# Run copying process for a CLI and asset type (skills or agents)
install_assets_for_cli() {
  local cli="$1"
  local type="$2" # "skills" or "agents"
  local force="$3"
  local dry_run="$4"

  local name
  name=$(get_cli_name "$cli")
  local dest_path
  dest_path=$(resolve_and_verify_path "$cli" "$type")
  local expanded_dest
  expanded_dest=$(expand_path "$dest_path")

  echo -e "\n${BLUE}Installing $type for $name into $dest_path...${NC}"

  # Read items from manifest section
  local manifest_items
  if ! manifest_items=$(parse_manifest_section "$type"); then
    echo -e "${RED}Failed to read manifest section '$type'.${NC}"
    return 1
  fi

  if [ -z "$manifest_items" ]; then
    echo -e "${YELLOW}No $type defined in manifest.yaml.${NC}"
    return 0
  fi

  local installed_count=0

  for item in $manifest_items; do
    local src_dir="$type/$item"
    local dest_dir="$expanded_dest/$item"

    if [ ! -d "$src_dir" ]; then
      echo -e "${YELLOW}Warning: Source directory '$src_dir' does not exist. Skipping.${NC}"
      continue
    fi

    local overwrite="false"

    if [ -e "$dest_dir" ]; then
      if [ "$force" = "true" ]; then
        overwrite="true"
      else
        echo -e "${YELLOW}$type '$item' already exists at '$dest_dir'.${NC}"
        read -p "Overwrite? [y/N/a/q]: " overwrite_choice
        case "$overwrite_choice" in
          [yY]*) overwrite="true" ;;
          [aA]*) force="true"; overwrite="true" ;;
          [qQ]*) echo -e "${RED}Installation aborted by user.${NC}"; exit 1 ;;
          *) overwrite="false" ;;
        esac
      fi

      if [ "$overwrite" = "true" ]; then
        if [ "$dry_run" = "true" ]; then
          echo -e "${BLUE}[Dry Run] Would overwrite '$dest_dir' with '$src_dir'${NC}"
          installed_count=$((installed_count + 1))
        else
          rm -rf "$dest_dir"
          mkdir -p "$(dirname "$dest_dir")"
          cp -R "$src_dir" "$dest_dir"
          echo -e "${GREEN}Overwrote '$dest_dir'${NC}"
          installed_count=$((installed_count + 1))
        fi
      else
        echo -e "${YELLOW}Skipped '$item'${NC}"
      fi
    else
      # Destination does not exist
      if [ "$dry_run" = "true" ]; then
        echo -e "${BLUE}[Dry Run] Would install '$src_dir' to '$dest_dir'${NC}"
        installed_count=$((installed_count + 1))
      else
        mkdir -p "$(dirname "$dest_dir")"
        cp -R "$src_dir" "$dest_dir"
        echo -e "${GREEN}Installed '$dest_dir'${NC}"
        installed_count=$((installed_count + 1))
      fi
    fi
  done

  # Save timestamp file
  if [ "$dry_run" != "true" ] && [ "$installed_count" -gt 0 ]; then
    mkdir -p "$expanded_dest"
    date +"%Y-%m-%d %H:%M:%S" > "$expanded_dest/.last_installed"
  fi

  if [ "$dry_run" = "true" ]; then
    echo -e "${BLUE}[Dry Run] Completed. Would install $installed_count $type into $dest_path${NC}"
  else
    echo -e "${GREEN}Installed $installed_count $type into $dest_path${NC}"
  fi
}

# Main execution flow
ACTION="install"
DRY_RUN="false"
FORCE="false"
SELECTED_CLIS=""

# Parse flags & parameters
while [ "$#" -gt 0 ]; do
  case "$1" in
    -h|--help)
      show_help
      exit 0
      ;;
    -f|--force)
      FORCE="true"
      shift
      ;;
    -d|--dry-run)
      DRY_RUN="true"
      shift
      ;;
    -l|--list)
      ACTION="list"
      shift
      ;;
    -s|--status)
      ACTION="status"
      shift
      ;;
    -a|--all)
      SELECTED_CLIS="claude copilot agy gemini codex opencode"
      shift
      ;;
    claude|copilot|agy|gemini|codex|opencode)
      add_to_selected "$1"
      shift
      ;;
    *)
      echo -e "${RED}Error: Unknown argument '$1'${NC}" >&2
      show_help
      exit 1
      ;;
  esac
done

if [ "$ACTION" = "list" ]; then
  list_clis
  exit 0
fi

if [ "$ACTION" = "status" ]; then
  if [ -z "$SELECTED_CLIS" ]; then
    SELECTED_CLIS="claude copilot agy gemini codex opencode"
  fi
  echo -e "${CYAN}=== CLI Skills & Agents Status ===${NC}\n"
  for cli in $SELECTED_CLIS; do
    show_cli_status "$cli"
  done
  exit 0
fi

# Default Action: Install
if [ -z "$SELECTED_CLIS" ]; then
  interactive_menu
fi

# Run installer for every selected CLI (both skills and agents)
for cli in $SELECTED_CLIS; do
  install_assets_for_cli "$cli" "skills" "$FORCE" "$DRY_RUN"
  install_assets_for_cli "$cli" "agents" "$FORCE" "$DRY_RUN"
done

echo -e "\n${GREEN}Done!${NC}"
