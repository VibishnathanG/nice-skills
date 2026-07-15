#!/usr/bin/env bash
#
# revert.sh - Reverts skills & agents installed by install.sh
#
# Removes skills and agents listed in manifest.yaml from target CLI directories.
# Supports interactive mode, CLI flags, dry-runs, and confirmation prompts.

# Exit immediately if a command exits with a non-zero status
set -e

# Setup ANSI color codes for console output
if [ -t 1 ]; then
  GREEN='\033[0;32m'
  RED='\033[0;31m'
  BLUE='\033[0;34m'
  YELLOW='\033[1;33m'
  CYAN='\033[0;36m'
  NC='\033[0m' # No Color
else
  GREEN=''
  RED=''
  BLUE=''
  YELLOW=''
  CYAN=''
  NC=''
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

# Get human-readable display name for a CLI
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
  echo -e "AI Agent Skills & Agent Profiles Distribution Reverter"
  echo -e "Usage: $0 [options] [CLIs...]"
  echo -e ""
  echo -e "Options:"
  echo -e "  -a, --all        Revert skills & agents for all supported CLIs"
  echo -e "  -f, --force      Revert skills & agents without asking for confirmation"
  echo -e "  -d, --dry-run    Preview deletion steps without removing files"
  echo -e "  -h, --help       Show this help message"
  echo -e ""
  echo -e "CLIs:"
  echo -e "  claude           Claude Code (~/.claude/skills | ~/.claude/agents)"
  echo -e "  copilot          GitHub Copilot (~/.copilot/skills | ~/.copilot/agents)"
  echo -e "  agy              AGY CLI (~/.agents/skills | ~/.agents/agents)"
  echo -e "  gemini           Gemini CLI"
  echo -e "  codex            Codex CLI"
  echo -e "  opencode         OpenCode"
  echo -e ""
  echo -e "If no CLI is provided, the script runs in interactive mode."
}

# Interactive selection menu for CLI choices
interactive_menu() {
  echo -e "${CYAN}=== AI Agent Skills & Agents Reverter ===${NC}"
  echo "Which CLI(s) do you want to revert skills & agents for?"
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

# Revert assets for a specific CLI and asset type (skills or agents)
revert_assets_for_cli() {
  local cli="$1"
  local type="$2" # "skills" or "agents"
  local force="$3"
  local dry_run="$4"

  local name
  name=$(get_cli_name "$cli")
  local dest_path
  if [ "$type" = "skills" ]; then
    dest_path=$(get_cli_skills_path "$cli")
  else
    dest_path=$(get_cli_agents_path "$cli")
  fi
  local expanded_dest
  expanded_dest=$(expand_path "$dest_path")

  if [ -z "$expanded_dest" ]; then
    echo -e "${YELLOW}Path for $name $type is not configured. Skipping.${NC}"
    return 0
  fi

  if [ ! -d "$expanded_dest" ]; then
    echo -e "${YELLOW}Destination directory for $name $type does not exist ($dest_path). Nothing to revert.${NC}"
    return 0
  fi

  echo -e "\n${BLUE}Reverting $type for $name from $dest_path...${NC}"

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

  local reverted_count=0

  for item in $manifest_items; do
    local dest_dir="$expanded_dest/$item"

    if [ -e "$dest_dir" ]; then
      local do_delete="false"

      if [ "$force" = "true" ]; then
        do_delete="true"
      else
        echo -e "${YELLOW}$type '$item' is installed at '$dest_dir'.${NC}"
        read -p "Remove it? [y/N/a/q]: " choice
        case "$choice" in
          [yY]*) do_delete="true" ;;
          [aA]*) force="true"; do_delete="true" ;;
          [qQ]*) echo -e "${RED}Revert aborted by user.${NC}"; exit 1 ;;
          *) do_delete="false" ;;
        esac
      fi

      if [ "$do_delete" = "true" ]; then
        if [ "$dry_run" = "true" ]; then
          echo -e "${BLUE}[Dry Run] Would remove '$dest_dir'${NC}"
          reverted_count=$((reverted_count + 1))
        else
          rm -rf "$dest_dir"
          echo -e "${RED}Removed '$dest_dir'${NC}"
          reverted_count=$((reverted_count + 1))
        fi
      else
        echo -e "${YELLOW}Skipped '$item'${NC}"
      fi
    fi
  done

  # Post-revert cleanups: delete timestamp and clean empty folders
  if [ "$dry_run" != "true" ] && [ "$reverted_count" -gt 0 ]; then
    if [ -f "$expanded_dest/.last_installed" ]; then
      rm -f "$expanded_dest/.last_installed"
    fi
    # Recursively find and delete empty subdirectories left behind (like custom/, anthropic/, etc.)
    find "$expanded_dest" -type d -empty -delete 2>/dev/null || true
  fi

  if [ "$dry_run" = "true" ]; then
    echo -e "${BLUE}[Dry Run] Completed. Would remove $reverted_count $type from $dest_path${NC}"
  else
    echo -e "${GREEN}Reverted $reverted_count $type from $dest_path${NC}"
  fi
}

# Main execution flow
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

if [ -z "$SELECTED_CLIS" ]; then
  interactive_menu
fi

# Run reverter for every selected CLI (both skills and agents)
for cli in $SELECTED_CLIS; do
  revert_assets_for_cli "$cli" "skills" "$FORCE" "$DRY_RUN"
  revert_assets_for_cli "$cli" "agents" "$FORCE" "$DRY_RUN"
done

echo -e "\n${GREEN}Revert process completed!${NC}"
