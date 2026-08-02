# AI Agent Skills & Multi-Asset Distribution Manager

A curated, personal distribution repository for managing, discovering, and installing **AI Agent Skills** (`SKILL.md`), **Agent Instructions/Profiles** (`.agent.md` / `instructions.md`), **Plugins**, **Instructions**, and **Model Context Protocol (MCP)** configurations across multiple AI coding CLIs (**Claude Code**, **GitHub Copilot CLI**, **AGY / Antigravity CLI**, **Gemini CLI**, **Codex CLI**, **OpenCode**).

This repository acts as your single source of truth for custom skills and agent behavior rules, enables zero-effort onboarding, performs incremental local syncing across multiple upstream git repositories, and manages vendored community assets without cluttering your main git history.

---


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
│   └── custom/                 # Custom local skills (e.g. devops-export, aws-security)
├── agents/                     # Local agent instructions & profiles
│   ├── anthropic-skills/       # Anthropic agent templates
│   ├── awesome-copilot/        # Awesome Copilot agent profiles (e.g. devops-expert.agent.md)
│   └── custom/                 # Custom agent profiles (e.g. devops-agent)
├── mcp/                        # Model Context Protocol server configurations & templates
│   ├── custom/                 # Free open-source templates (sqlite.json, filesystem.json, etc.)
│   └── mcp-servers/            # Synced reference MCP servers from modelcontextprotocol/servers
├── plugins/                    # Synced plugin extensions
├── instructions/               # Synced instruction files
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
| `--agents <name> [cli]` | Install a specific agent profile directly | `./install.sh --agents devops-expert claude` |
| `--plugins <name> [cli]` | Install a specific plugin directly | `./install.sh --plugins uizze copilot` |
| `--instructions <n> [cli]` | Install specific instruction files directly | `./install.sh --instructions attester copilot` |
| `--mcp <name> [cli]` | Install specific MCP server configurations directly | `./install.sh --mcp sqlite agy` |
| `[CLIs...]` | Specify target CLIs directly (space-separated) | `./install.sh claude agy` |

### Installation Examples

* **Install a single skill to AGY CLI:**
  ```bash
  ./install.sh --skills code-review agy
  ```
* **Install an MCP server template to AGY CLI:**
  ```bash
  ./install.sh --mcp sqlite agy
  ```
* **Preview batch installation from `manifest.yaml` for AGY and Copilot:**
  ```bash
  ./install.sh --dry-run agy copilot
  ```
* **Check current status across all configured CLIs:**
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

agents:
  - anthropic/coder-profile
  - github/copilot-profile
  - custom/devops-agent

mcp:
  - custom/sqlite.json
  # - custom/filesystem.json
  # - custom/fetch.json

plugins:
  # - awesome-copilot/uizze

instructions:
  # - awesome-copilot/attester-verify-packages.instructions.md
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

> [!TIP]
> To customize any path, copy `ai-agent-skills.conf.example` to `ai-agent-skills.conf` and export custom environment variable paths (e.g. `export AGY_SKILLS_PATH="~/.agents/skills"`).

---

## 🗑️ Reverting / Uninstalling (`revert.sh`)

To remove active manifest items from your CLI directories cleanly:
```bash
./revert.sh agy             # Revert active manifest assets from AGY
./revert.sh --all          # Revert active manifest assets across all 6 CLIs
./revert.sh --dry-run agy  # Preview deletion steps without removing files
```

---

## 🤝 Contributing

1. Fork this repository.
2. Add custom skills under `skills/custom/`, custom agent profiles under `agents/custom/`, or custom MCP templates under `mcp/custom/`.
3. Submit a Pull Request!
