# AI Agent Skills Distribution

A curated, personal distribution repository for managing and installing **AI Agent Skills** (`SKILL.md` compatible) across multiple AI coding CLIs. 

This repository acts as your single source of truth for custom skills, allows syncing across machines, and manages vendored upstream skills without cluttering your main git history.

---

## 📂 Repository Layout

```text
ai-agent-skills/
├── README.md
├── LICENSE
├── install.sh                  # Installs curated skills from manifest.yaml
├── update.sh                   # Refreshes upstream skill sources (git clone/pull)
├── manifest.yaml               # Curated list of active skills to install
├── ai-agent-skills.conf.example # Example path override configuration
├── skills/                     # Active skills ready for distribution
│   ├── anthropic/              # Skills originally sourced/adapted from Anthropic
│   ├── github/                 # Skills originally sourced/adapted from GitHub
│   ├── custom/                 # Your own custom skills (e.g. ask-only, aws-security)
│   └── experimental/           # Experimental skills in development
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
Run the installer interactively:
```bash
chmod +x install.sh
./install.sh
```

---

## ⚙️ Installer Options (`install.sh`)

`install.sh` acts like a package manager (e.g., Homebrew) for skills. It supports the following flags and arguments:

| Flag / Command | Description | Example |
|---|---|---|
| `-h`, `--help` | Show usage guidelines and descriptions | `./install.sh --help` |
| `-a`, `--all` | Install skills for all six supported CLIs | `./install.sh --all` |
| `-f`, `--force` | Overwrite existing skills at destinations without confirmation | `./install.sh --force claude` |
| `-d`, `--dry-run` | Preview installation steps without copying files | `./install.sh --dry-run` |
| `-l`, `--list` | List supported CLIs and their installation status | `./install.sh --list` |
| `-s`, `--status` | Show detailed configuration and installed skills stats | `./install.sh --status` |
| `[CLIs...]` | Specifying target CLIs directly (space-separated) | `./install.sh claude agy` |

### Usage Examples
* **Preview what would be installed for AGY and Copilot:**
  ```bash
  ./install.sh --dry-run agy copilot
  ```
* **Install for Claude Code and force-overwrite existing skills:**
  ```bash
  ./install.sh --force claude
  ```
* **Check current status of installed skills:**
  ```bash
  ./install.sh --status
  ```
  *Produces output like:*
  ```text
  Claude Code
  Destination:
    ~/.claude/skills

  Installed Skills
    5

  Last Updated
    2026-07-15 21:30:12
  ```

---

## 🛠️ How to Add Custom Skills

1. Create a new directory under `skills/custom/` containing a `SKILL.md` file:
   ```bash
   mkdir -p skills/custom/my-new-skill
   touch skills/custom/my-new-skill/SKILL.md
   ```
2. Write your prompt templates, system instructions, and schemas in `skills/custom/my-new-skill/SKILL.md`.
3. Add the skill to your curated `manifest.yaml` list:
   ```yaml
   skills:
     - custom/my-new-skill
   ```
4. Run `./install.sh` to copy the skill to your active coding CLIs.

---

## 🔄 How to Update Upstream Repositories

Run `./update.sh` to download/pull updates for remote repositories.
You can then examine new skills inside `upstream/anthropic-skills/` or `upstream/awesome-copilot/` and manually copy/adapt them to `skills/anthropic/` or `skills/github/` before adding them to `manifest.yaml`.

---

## 🗑️ How to Uninstall Skills

You can uninstall/revert skills either automatically using the reverter script or manually.

### Using the Reverter Script (`revert.sh`)
The `revert.sh` script selectively removes only the active skills listed in `manifest.yaml` from your target CLI's skills folder, leaving any other skills you might have intact. It also performs post-cleanup, deleting empty category directories and cleaning up `.last_installed` stamps.

| Flag / Command | Description | Example |
|---|---|---|
| `-h`, `--help` | Show usage guidelines and descriptions | `./revert.sh --help` |
| `-a`, `--all` | Revert skills for all six supported CLIs | `./revert.sh --all` |
| `-f`, `--force` | Revert skills at destinations without confirmation | `./revert.sh --force claude` |
| `-d`, `--dry-run` | Preview deletion steps without removing files | `./revert.sh --dry-run` |
| `[CLIs...]` | Specifying target CLIs directly (space-separated) | `./revert.sh claude agy` |

#### Revert Examples
* **Preview what would be reverted for Claude:**
  ```bash
  ./revert.sh --dry-run claude
  ```
* **Force revert skills for all CLIs:**
  ```bash
  ./revert.sh --force --all
  ```

### Manual Uninstallation
To remove installed skills manually, delete the folders under the respective CLI's skills directory.
For example, to remove all skills from Claude:
```bash
rm -rf ~/.claude/skills/*
```
Or to delete a single skill:
```bash
rm -rf ~/.claude/skills/custom/aws-security
```

---

## 💻 CLI Integration Guides

The installer works by copying `SKILL.md` folders into each CLI's designated skills directory, preserving the category structure (e.g. `category/skill-name/SKILL.md`).

### Using with Claude Code
- **Default Skills Location:** `~/.claude/skills`
- **Verification:** Run `claude` in a directory containing your project. Claude Code automatically scans its skills folder for custom prompt rules.

### Using with GitHub Copilot
- **Default Skills Location:** `~/.copilot/skills`
- **Verification:** Run `copilot` CLI instructions. GitHub Copilot will inherit instructions defined inside active `SKILL.md` files.

### Using with AGY
- **Default Skills Location:** `~/.agents/skills`
- **Verification:** AGY CLI loads instructions dynamically from matching directories.

### Using with Gemini CLI
- **Default Skills Location:** Not standardized. Customize inside `ai-agent-skills.conf` or specify interactively (e.g., `~/.gemini/skills`).

### Using with Codex CLI
- **Default Skills Location:** Customize inside `ai-agent-skills.conf` or specify interactively (e.g., `~/.codex/skills`).

### Using with OpenCode
- **Default Skills Location:** Customize inside `ai-agent-skills.conf` or specify interactively (e.g., `~/.opencode/skills`).

---

## 🔌 Model Context Protocol (MCP) Note

> [!IMPORTANT]
> **Model Context Protocol (MCP)** servers are external APIs or microservices configured inside the host editor/tool configurations. They are **NOT** file-based `SKILL.md` directories and are therefore **NOT** managed or copied by this repository. 
> For instructions on setting up MCP servers, please see [docs/mcp-configuration.md](file:///Main_Workspace/imp_temp-workspace/skill_and_agents-repo/docs/mcp-configuration.md).

---

## 🤝 Contributing

1. Fork this repository.
2. Add your custom skills under `skills/custom/` with descriptive `SKILL.md` contents.
3. Submit a Pull Request outlining the benefits of your custom skill!
