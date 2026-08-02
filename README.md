# AI Agent Skills & Multi-Asset Distribution Manager

A curated, personal distribution repository for managing, discovering, and installing **AI Agent Skills** (`SKILL.md`), **Agent Instructions/Profiles** (`.agent.md` / `instructions.md`), **Plugins**, **Instructions**, and **Model Context Protocol (MCP)** configurations across multiple AI coding CLIs (**Claude Code**, **GitHub Copilot CLI**, **AGY / Antigravity CLI**, **Gemini CLI**, **Codex CLI**, **OpenCode**).

This repository acts as your single source of truth for custom skills and agent behavior rules, enables zero-effort onboarding, performs incremental local syncing across multiple upstream git repositories, and manages vendored community assets without cluttering your main git history.

---

## ⚡ Zero-Effort Quick Start

For anyone cloning this repository, getting all upstream skills, agents, and MCP servers running takes just **two commands**:

### 1. Update & Sync Upstream Repositories
Pull and incrementally sync skills, agents, plugins, instructions, and MCP servers from configured upstream repositories:
```bash
./update.sh
```
*This clones/pulls remote sources (Anthropic Skills, Awesome Copilot, MCP Reference Servers) into `upstream/` and incrementally syncs their assets into your local `skills/`, `agents/`, `plugins/`, `instructions/`, and `mcp/` directories.*

You can also pull and sync any custom git repository URL on the fly:
```bash
./update.sh https://github.com/github/awesome-copilot.git
```

### 2. Install to Your Target CLIs
Run the installer to deploy all curated assets specified in `manifest.yaml` to your active CLI directories:
```bash
chmod +x install.sh
./install.sh agy copilot       # Install for specific CLIs
./install.sh --all             # Install for all 6 supported CLIs
```
*(If `upstream/` has not been synced yet, `./install.sh` will automatically prompt and run `./update.sh` for you first!)*

---

## 🗺️ Multi-CLI Configuration & Path Reference

Here is the complete reference matrix for asset installation paths, native configuration files, and server registration mechanisms across all 6 supported AI coding CLIs:

| CLI Tool | MCP Servers Configuration (`mcpServers`) | Skills Directory (`SKILL.md`) | Agents Directory (`.agent.md`) | Instructions Directory (`.instructions.md`) | Native Config & Index Files |
|---|---|---|---|---|---|
| **Claude Code** (`claude`) | `~/.claude/mcp.json`<br>`~/.claude/claude_desktop_config.json`<br>`~/.config/Claude/claude_desktop_config.json` | `~/.claude/skills/<skill_name>/` | `~/.claude/agents/` | `~/.claude/agents/` | `~/.claude/settings.json` |
| **GitHub Copilot** (`copilot`) | `~/.copilot/mcp.json`<br>`~/.config/Code/User/mcp.json` (VS Code)<br>`~/.config/Cursor/User/mcp.json` (Cursor) | `~/.copilot/skills/<skill_name>/` | `~/.copilot/agents/` | `~/.copilot/agents/` | `~/.config/Code/User/settings.json`<br>`~/.copilot/config.json` |
| **AGY / Antigravity CLI** (`agy`) | `~/.gemini/config/mcp_config.json`<br>`~/.gemini/antigravity-cli/mcp.json`<br>`~/.gemini/antigravity-cli/settings.json` | `~/.gemini/antigravity-cli/skills/<skill_name>/`<br>`~/.gemini/skills/<skill_name>/` | `~/.agents/agents/` | `~/.agents/agents/` | `~/.gemini/antigravity-cli/skills.json`<br>`~/.gemini/antigravity-cli/settings.json` |
| **Gemini CLI** (`gemini`) | `~/.gemini/config/mcp_config.json`<br>`~/.gemini/mcp.json` | `~/.gemini/skills/<skill_name>/` | `~/.gemini/agents/` | `~/.gemini/agents/` | `~/.gemini/settings.json` |
| **Codex CLI** (`codex`) | `~/.codex/mcp_config.json`<br>`~/.codex/mcp.json` | `~/.codex/skills/<skill_name>/` | `~/.codex/agents/` | `~/.codex/agents/` | `~/.codex/config.json` |
| **OpenCode** (`opencode`) | `~/.opencode/mcp_config.json`<br>`~/.opencode/mcp.json` | `~/.opencode/skills/<skill_name>/` | `~/.opencode/agents/` | `~/.opencode/agents/` | `~/.opencode/opencode.json` |

> [!TIP]
> Running `./install.sh [cli]` automatically deploys skills, agents, and instructions **and dynamically registers MCP servers inside the native configuration files listed above**. Running `./revert.sh [cli]` removes installed files and deregisters MCP servers from all configuration files.

---

## 🤖 How Each CLI Uses Assets (Auto-Picked vs Explicit)

| CLI Tool | Asset Type | Triggering Mechanism | How It Works |
|---|---|---|---|
| **Claude Code** (`claude`) | **Skills** | 🤖 **Auto-Picked** | Loaded at startup. Claude matches your prompt against the skill's `description:`. E.g., *"Audit my CI/CD pipeline"* -> triggers `devsecops-pipeline-audit`. |
| | **Agents** | 🤖 **Auto-Picked & CLI Flag** | Auto-loads global rules from `~/.claude/agents/`. You can also launch a persona directly: `claude --system-prompt-file ~/.claude/agents/custom/devsecops-engineer.agent.md`. |
| | **MCP** | 🤖 **Auto-Picked** | Spawns configured MCP tools automatically at startup. |
| **AGY CLI** (`agy`) | **Skills** | 🤖 **Auto-Picked** | AGY loads all skills under `builtin/skills` as available system instructions. Prompts auto-trigger relevant skills. |
| | **Agents** | 🎯 **Explicitly Triggered** | Launch specific subagent personas using the `--agent` flag: `agy --agent custom/devsecops-engineer` or `agy --agent custom/aiops-mlops-architect`. |
| | **MCP** | 🤖 **Auto-Picked** | AGY auto-spawns all MCP servers in `~/.agents/mcp/` at startup. |
| **GitHub Copilot** (`copilot`) | **Skills** | 🤖 **Auto-Picked & Mention** | Auto-indexes prompt expansion skills. You can also mention skills in chat or via slash commands. |
| | **Agents** | 🤖 **Auto-Picked** | Reads rules in `~/.copilot/agents` to steer code formatting, architecture, and libraries. |

---

## ⚡ Token Consumption & Performance

> [!NOTE]
> **Does installing many skills increase token consumption for unused skills?**  
> **NO.** Modern AI CLIs (Claude Code, AGY, Copilot) use **Lazy / Deferred Context Injection**:
> - **Skills Indexing**: At startup, only lightweight skill metadata (`name` and `description`, ~20 tokens) is indexed.
> - **Lazy Loading**: The full `SKILL.md` body (which may contain thousands of tokens) is **ONLY loaded into the active token context when the skill is explicitly matched or triggered** by your prompt.
> - Installing 50+ skills adds virtually zero token overhead to your normal chat conversations!

---

## 🔍 How to View & Inspect Installed Assets

### 1. Using Installer Commands
```bash
./install.sh --status   # Detailed status, paths, installed counts & timestamps for all CLIs
./install.sh --list     # List installed CLI availability on your system
```

### 2. Manual Directory Inspection (Single Block for All 6 CLIs)
```bash
# --- AGY / Antigravity CLI ---
ls -la ~/.gemini/antigravity-cli/builtin/skills/   # Skills
ls -la ~/.agents/agents/                            # Agents & Instructions
ls -la ~/.agents/mcp/                               # MCP configurations

# --- Claude Code ---
ls -la ~/.claude/skills/                            # Skills
ls -la ~/.claude/agents/                            # Agents & Instructions
ls -la ~/.claude/mcp/                               # MCP configurations

# --- GitHub Copilot CLI ---
ls -la ~/.copilot/skills/                           # Skills
ls -la ~/.copilot/agents/                           # Agents & Instructions
ls -la ~/.copilot/mcp/                              # MCP configurations

# --- Gemini CLI ---
ls -la ~/.gemini/skills/                            # Skills
ls -la ~/.gemini/agents/                            # Agents & Instructions
ls -la ~/.gemini/mcp/                               # MCP configurations

# --- Codex CLI ---
ls -la ~/.codex/skills/                             # Skills
ls -la ~/.codex/agents/                             # Agents & Instructions
ls -la ~/.codex/mcp/                                # MCP configurations

# --- OpenCode ---
ls -la ~/.opencode/skills/                          # Skills
ls -la ~/.opencode/agents/                          # Agents & Instructions
ls -la ~/.opencode/mcp/                             # MCP configurations
```

---

## 💡 Key Features & Use Cases

1. **Multi-Repository Asset Syncing**: Automatically clone and traverse external community repos (such as [Awesome Copilot](https://github.com/github/awesome-copilot), [Anthropic Skills](https://github.com/anthropics/skills), and [MCP Reference Servers](https://github.com/modelcontextprotocol/servers)) to incrementally sync skills, agents, instructions, plugins, MCP servers, and hooks into your local workspace.
2. **Curated Batch Installation (`manifest.yaml`)**: Install curated sets of skills, agent personas, and MCP servers across CLIs in a single command.
3. **On-Demand Targeted Installation**: Install specific individual skills, agent profiles, or MCP servers on demand without editing configuration files (e.g., `./install.sh --skills code-review agy` or `./install.sh --mcp sqlite agy`).
4. **Isolated Custom Extensions**: Maintain private or team-specific custom skills under `skills/custom/`, `agents/custom/`, or `mcp/custom/` without risk of merge conflicts or upstream overwrite.

---

## 📂 Repository Layout

```text
ai-agent-skills/
├── README.md
├── LICENSE
├── install.sh                  # Installer for curated (manifest.yaml) & targeted assets
├── revert.sh                   # Reverts/Uninstalls active assets from CLI folders
├── update.sh                   # Multi-repo updater & asset traversal script
├── manifest.yaml               # Curated list of active skills, agents, and MCPs to install
├── ai-agent-skills.conf.example # Example path override configuration
├── skills/                     # Local skills (category & repo-organized)
│   ├── anthropic-skills/       # Synced skills from Anthropic
│   ├── awesome-copilot/        # Synced skills from Awesome Copilot
│   ├── github/                 # Curated GitHub skills
│   └── custom/                 # Custom local skills (e.g. devsecops-pipeline-audit)
├── agents/                     # Local agent instructions & profiles
│   ├── anthropic-skills/       # Anthropic agent templates
│   ├── awesome-copilot/        # Awesome Copilot agent profiles (e.g. devops-expert.agent.md)
│   └── custom/                 # Custom agent profiles (e.g. devsecops-engineer.agent.md)
├── instructions/               # Local custom instruction files
│   └── custom/                 # DevSecOps, MLOps, Async Python, Reliability standards
├── mcp/                        # Model Context Protocol server configurations & templates
│   ├── custom/                 # Free open-source templates (sqlite.json, filesystem.json, etc.)
│   └── mcp-servers/            # Synced reference MCP servers from modelcontextprotocol/servers
├── plugins/                    # Synced plugin extensions
├── hooks/                      # Synced workspace hooks
└── upstream/                   # Local clones of remote repositories (git-ignored)
    ├── anthropic-skills/
    ├── awesome-copilot/
    └── mcp-servers/
```

---

## ⚙️ Installer Options (`install.sh`)

`install.sh` acts like a package manager (e.g., Homebrew) for AI skills, agents, plugins, instructions, and MCP servers.

| Flag / Command | Description | Example |
|---|---|---|
| `-h`, `--help` | Show usage guidelines and descriptions | `./install.sh --help` |
| `-a`, `--all` | Install all manifest assets for all 6 supported CLIs | `./install.sh --all` |
| `-f`, `--force` | Overwrite existing assets at destinations without confirmation | `./install.sh --force claude` |
| `-d`, `--dry-run` | Preview installation steps without copying files | `./install.sh --dry-run` |
| `-l`, `--list` | List supported CLIs and their installation status | `./install.sh --list` |
| `-s`, `--status` | Show detailed configuration, skills, and agents status | `./install.sh --status` |
| `--skills <name> [cli]` | Install a specific skill folder/file directly | `./install.sh --skills code-review agy` |
| `--agents <name> [cli]` | Install a specific agent profile directly | `./install.sh --agents devops-engineer claude` |
| `--plugins <name> [cli]` | Install a specific plugin directly | `./install.sh --plugins uizze copilot` |
| `--instructions <n> [cli]` | Install specific instruction files directly | `./install.sh --instructions devsecops-compliance copilot` |
| `--mcp <name> [cli]` | Install specific MCP server configurations directly | `./install.sh --mcp sqlite agy` |
| `[CLIs...]` | Specify target CLIs directly (space-separated) | `./install.sh claude agy` |

### Installation Examples

* **Batch Install All Manifest Assets for AGY CLI:**
  ```bash
  ./install.sh agy
  ```
* **Batch Install Only Skills from Manifest for AGY CLI:**
  ```bash
  ./install.sh --skills agy
  ```
* **Batch Install Only MCP Servers from Manifest for AGY CLI:**
  ```bash
  ./install.sh --mcp agy
  ```
* **Install a Specific Single Skill on demand:**
  ```bash
  ./install.sh --skills devsecops-pipeline-audit agy
  ```
* **Install a Specific Single MCP Server on demand:**
  ```bash
  ./install.sh --mcp sqlite agy
  ```
* **Check Current Installation Status Across All Configured CLIs:**
  ```bash
  ./install.sh --status
  ```

---

## 📋 Manifest File Format (`manifest.yaml`)

When running `./install.sh [CLIs...]`, the script reads [manifest.yaml](file:///Main_Workspace/AIops-MLops/workspace/skill_and_agents-repo/manifest.yaml) to determine which items to batch install:

```yaml
skills:
  - anthropic/debugging
  - anthropic/python
  - github/code-review
  - custom/devops-export
  - custom/aws-security
  - custom/devsecops-pipeline-audit
  - custom/aiops-log-anomaly-analyzer
  - custom/mlops-model-governance
  - custom/cloud-multi-architect
  - custom/linux-network-troubleshooter

agents:
  - anthropic/coder-profile
  - github/copilot-profile
  - custom/devops-agent
  - custom/devsecops-engineer.agent.md
  - custom/aiops-mlops-architect.agent.md
  - custom/site-reliability-engineer.agent.md

instructions:
  - custom/devsecops-compliance.instructions.md
  - custom/mlops-pipeline-standards.instructions.md
  - custom/cloud-infrastructure-as-code.instructions.md
  - custom/python-async-high-performance.instructions.md
  - custom/system-design-reliability.instructions.md

mcp:
  - custom/filesystem.json
  - custom/fetch.json
```

---

## 📍 Default CLI Target Paths

`install.sh` and `revert.sh` support out-of-the-box target path fallbacks for all 6 supported CLIs:

| CLI Tool | Target Skills Directory | Target Agents Directory | Target MCP Directory |
|---|---|---|---|
| **Claude Code** (`claude`) | `~/.claude/skills` | `~/.claude/agents` | `~/.claude/mcp` |
| **GitHub Copilot** (`copilot`) | `~/.copilot/skills` | `~/.copilot/agents` | `~/.copilot/mcp` |
| **AGY / Antigravity CLI** (`agy`) | `~/.gemini/antigravity-cli/builtin/skills` | `~/.agents/agents` | `~/.agents/mcp` |
| **Gemini CLI** (`gemini`) | `~/.gemini/skills` | `~/.gemini/agents` | `~/.gemini/mcp` |
| **Codex CLI** (`codex`) | `~/.codex/skills` | `~/.codex/agents` | `~/.codex/mcp` |
| **OpenCode** (`opencode`) | `~/.opencode/skills` | `~/.opencode/agents` | `~/.opencode/mcp` |

---

## 🗑️ Reverting / Uninstalling (`revert.sh`)

To remove active manifest items from your CLI directories cleanly:
```bash
./revert.sh agy             # Revert all active manifest categories from AGY
./revert.sh --skills agy    # Revert only manifest skills from AGY
./revert.sh --mcp agy       # Revert only manifest MCP servers from AGY
./revert.sh --all          # Revert active manifest assets across all 6 CLIs
./revert.sh --dry-run agy  # Preview deletion steps without removing files
```

---

## 🤝 Contributing

1. Fork this repository.
2. Add custom skills under `skills/custom/`, custom agent profiles under `agents/custom/`, or custom MCP templates under `mcp/custom/`.
3. Submit a Pull Request!
