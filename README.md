# AI Agent Skills & Agent Profiles Distribution

A curated, personal distribution repository for managing and installing **AI Agent Skills** (`SKILL.md` compatible) and **Agent Instructions/Profiles** (`instructions.md` compatible) across multiple AI coding CLIs. 

This repository acts as your single source of truth for custom skills and agent behavior rules, allows syncing across machines, and manages vendored upstream skills without cluttering your main git history.

---

## 📂 Repository Layout

```text
ai-agent-skills/
├── README.md
├── LICENSE
├── install.sh                  # Installs curated skills & agents from manifest.yaml
├── revert.sh                   # Reverts/Uninstalls skills & agents in manifest.yaml
├── update.sh                   # Refreshes upstream skill sources (git clone/pull)
├── manifest.yaml               # Curated list of active skills & agents to install
├── skills.md                   # Central skills developer handbook
├── ai-agent-skills.conf.example # Example path override configuration
├── skills/                     # Active file-based skills (category-organized)
│   ├── anthropic/              # Skills adapted from Anthropic
│   ├── github/                 # Skills adapted from GitHub
│   └── custom/                 # Your own custom skills (e.g. devops-export, aws-security)
├── agents/                     # Active agent instruction profiles (category-organized)
│   ├── anthropic/              # Anthropic agent templates (e.g. coder-profile)
│   ├── github/                 # GitHub Copilot agent profiles (e.g. copilot-profile)
│   └── custom/                 # Your custom agent instructions (e.g. devops-agent)
├── upstream/                   # Untouched clones of remote repositories (ignored by git)
│   ├── anthropic-skills/
│   └── awesome-copilot/
└── docs/                       # Supporting documentation
    └── mcp-configuration.md    # Guide on MCP servers (configured separately)
```

---

## ⚡ Quick Start

### 1. Update Upstream Repositories
Pull the latest official skills from Anthropic and GitHub:
```bash
./update.sh
```
*This clones or pulls remote resources to `upstream/` without installing them.*

### 2. Configure Your Custom Paths (Optional)
If you want to configure or override target paths for Gemini, Codex, OpenCode, or other CLIs:
```bash
cp ai-agent-skills.conf.example ai-agent-skills.conf
```
Edit `ai-agent-skills.conf` as needed. If not configured, the installer will prompt you and offer to write to `~/.ai-agent-skills.conf`.

### 3. Run the Installer
Run the installer interactively to copy both skills and agents:
```bash
chmod +x install.sh
./install.sh
```

---

## ⚙️ Installer Options (`install.sh`)

`install.sh` acts like a package manager (e.g., Homebrew) for skills and agent instructions. It supports the following flags:

| Flag / Command | Description | Example |
|---|---|---|
| `-h`, `--help` | Show usage guidelines and descriptions | `./install.sh --help` |
| `-a`, `--all` | Install skills & agents for all six supported CLIs | `./install.sh --all` |
| `-f`, `--force` | Overwrite existing assets at destinations without confirmation | `./install.sh --force claude` |
| `-d`, `--dry-run` | Preview installation steps without copying files | `./install.sh --dry-run` |
| `-l`, `--list` | List supported CLIs and their installation status | `./install.sh --list` |
| `-s`, `--status` | Show detailed configuration, skills, and agents status | `./install.sh --status` |
| `[CLIs...]` | Specifying target CLIs directly (space-separated) | `./install.sh claude agy` |

### Installation Examples
* **Preview what would be installed for AGY and Copilot:**
  ```bash
  ./install.sh --dry-run agy copilot
  ```
* **Install for Claude Code and force-overwrite existing assets:**
  ```bash
  ./install.sh --force claude
  ```
* **Check current status of installed skills & agents:**
  ```bash
  ./install.sh --status
  ```
  *Produces output like:*
  ```text
  Claude Code
  Skills Destination:
    ~/.claude/skills
  Skills Installed:
    5

  Agents Destination:
    ~/.claude/agents
  Agents Installed:
    3

  Last Updated:
    2026-07-15 22:05:00
  ----------------------------------------
  ```

---

## 🗑️ How to Uninstall Skills & Agents

You can uninstall/revert installed assets either automatically using the reverter script or manually.

### Using the Reverter Script (`revert.sh`)
The `revert.sh` script selectively removes only the active skills and agents listed in `manifest.yaml` from your target CLI's folders, leaving any other files intact. It also performs post-cleanup, deleting empty category directories and cleaning up `.last_installed` stamps.

| Flag / Command | Description | Example |
|---|---|---|
| `-h`, `--help` | Show usage guidelines and descriptions | `./revert.sh --help` |
| `-a`, `--all` | Revert skills & agents for all six supported CLIs | `./revert.sh --all` |
| `-f`, `--force` | Revert assets at destinations without confirmation | `./revert.sh --force claude` |
| `-d`, `--dry-run` | Preview deletion steps without removing files | `./revert.sh --dry-run` |
| `[CLIs...]` | Specifying target CLIs directly (space-separated) | `./revert.sh claude agy` |

#### Revert Examples
* **Preview what would be reverted for Claude:**
  ```bash
  ./revert.sh --dry-run claude
  ```
* **Force revert skills & agents for all CLIs:**
  ```bash
  ./revert.sh --force --all
  ```

### Manual Uninstallation
To remove installed assets manually, delete the folders under the respective CLI's directories:
```bash
rm -rf ~/.claude/skills/custom/aws-security
rm -rf ~/.claude/agents/custom/devops-agent
```

---

## 💻 CLI Integration, Skills, Agents & MCP Setup Guide

The installer copies `SKILL.md` folders into each CLI's designated skills directory and `instructions.md` folders into designated agents directory. Below is the detailed integration handbook for all six supported CLIs.

---

### 1. Claude Code
* **Default Skills Location**: `~/.claude/skills`
* **Default Agents Location**: `~/.claude/agents`

#### How to Use Skills & Agents:
* **Skills**: Placed under `~/.claude/skills/<category>/<skill-name>/SKILL.md`. Claude automatically loads these skills at startup. Trigger them in chat by referencing the skill name or context (e.g. *"Perform a security audit using our devsecops skill"*).
* **Agents**: Placed under `~/.claude/agents/<category>/<agent-name>/instructions.md`. Use these to configure system personas. You can launch Claude with a specific agent's instructions by passing it as a flag or loading it into the environment.

#### Model Context Protocol (MCP) Configuration:
Claude Code reads MCP server configurations from the standard Claude Desktop configuration file.
* **Config Path**: `~/.claude/claude_desktop_config.json`
* **Configuration Format**:
  ```json
  {
    "mcpServers": {
      "sqlite": {
        "command": "uvx",
        "args": ["mcp-server-sqlite", "--db-path", "~/development.db"]
      },
      "postgres": {
        "command": "npx",
        "args": ["-y", "@modelcontextprotocol/server-postgres", "postgresql://localhost/mydb"]
      }
    }
  }
  ```
* **CLI Integration Flag**: You can launch Claude Code referencing a specific server:
  ```bash
  claude --mcp sqlite
  ```

---

### 2. GitHub Copilot CLI
* **Default Skills Location**: `~/.copilot/skills`
* **Default Agents Location**: `~/.copilot/agents`

#### How to Use Skills & Agents:
* **Skills**: Copilot uses skills located in `~/.copilot/skills` to expand completion patterns and code summaries. Trigger them using CLI commands or slash commands inside the copilot shell environment.
* **Agents**: Copilot reads global behavior rules from `~/.copilot/agents`. These profiles guide prompt formation, response formatting, and default library versions used in completions.

#### Model Context Protocol (MCP) Configuration:
GitHub Copilot CLI does not support native MCP server execution directly. Instead, MCP servers are configured in the IDE host (VS Code or Cursor) where the Copilot extension connects.
* **VS Code Path**: Configure via `settings.json` under your Copilot or secondary MCP bridge extensions.
* **Configuration Format**:
  ```json
  {
    "github.copilot.mcp.servers": {
      "filesystem": {
        "command": "npx",
        "args": ["-y", "@modelcontextprotocol/server-filesystem", "/path/to/project"]
      }
    }
  }
  ```

---

### 3. AGY CLI
* **Default Skills Location**: `~/.agents/skills`
* **Default Agents Location**: `~/.agents/agents`

#### How to Use Skills & Agents:
* **Skills**: AGY loads dynamic toolkits and schemas from `~/.agents/skills`. Once installed, AGY agents can call tools declared under these skills.
* **Agents**: Personalities and system directives are loaded from `~/.agents/agents`. Run specific agents using the executable:
  ```bash
  agy --agent custom/devops-agent
  ```

#### Model Context Protocol (MCP) Configuration:
AGY integrates natively with MCP servers to add tools to its subagents.
* **Config Path**: `~/.agents/mcp.json`
* **Configuration Format**:
  ```json
  {
    "servers": {
      "github": {
        "command": "npx",
        "args": ["-y", "@modelcontextprotocol/server-github"],
        "env": {
          "GITHUB_PERSONAL_ACCESS_TOKEN": "YOUR_TOKEN"
        }
      }
    }
  }
  ```

---

### 4. Gemini CLI
* **Default Skills Location**: `~/.gemini/skills` (Configure in `ai-agent-skills.conf`)
* **Default Agents Location**: `~/.gemini/agents` (Configure in `ai-agent-skills.conf`)

#### How to Use Skills & Agents:
* **Skills**: Gemini CLI scans the skills directory for rule files to feed into the system instructions API call.
* **Agents**: Agent configurations are read at runtime. Launch the CLI loading a specific profile:
  ```bash
  gemini --profile custom/devops-agent
  ```

#### Model Context Protocol (MCP) Configuration:
Integrate external database and documentation tools using MCP.
* **Config Path**: `~/.gemini/mcp.json`
* **Configuration Format**:
  ```json
  {
    "mcp": {
      "servers": {
        "fetch": {
          "command": "uvx",
          "args": ["mcp-server-fetch"]
        }
      }
    }
  }
  ```

---

### 5. Codex CLI
* **Default Skills Location**: `~/.codex/skills` (Configure in `ai-agent-skills.conf`)
* **Default Agents Location**: `~/.codex/agents` (Configure in `ai-agent-skills.conf`)

#### How to Use Skills & Agents:
* **Skills**: Codex dynamically compiles prompt expansions from `~/.codex/skills` when performing file completions.
* **Agents**: Select system behavior profiles loaded from `~/.codex/agents` using the Codex execution selector.

#### Model Context Protocol (MCP) Configuration:
* **Config Path**: `~/.codex/mcp.json`
* **Configuration Format**:
  ```json
  {
    "mcpServers": {
      "memory": {
        "command": "npx",
        "args": ["-y", "@modelcontextprotocol/server-memory"]
      }
    }
  }
  ```

---

### 6. OpenCode
* **Default Skills Location**: `~/.opencode/skills` (Configure in `ai-agent-skills.conf`)
* **Default Agents Location**: `~/.opencode/agents` (Configure in `ai-agent-skills.conf`)

#### How to Use Skills & Agents:
* **Skills**: OpenCode reads prompt rule mappings from `~/.opencode/skills` to structure standard workspace completion directives.
* **Agents**: System instructions are loaded from `~/.opencode/agents` to set global preferences (e.g. read-only, strict types).

#### Model Context Protocol (MCP) Configuration:
* **Config Path**: `~/.opencode/mcp.json`
* **Configuration Format**:
  ```json
  {
    "mcp": {
      "servers": {
        "sqlite": {
          "command": "uvx",
          "args": ["mcp-server-sqlite", "--db-path", "/var/data/app.db"]
        }
      }
    }
  }
  ```

---

## 🤝 Contributing

1. Fork this repository.
2. Add your custom skills under `skills/custom/` or agent profiles under `agents/custom/`.
3. Submit a Pull Request!
