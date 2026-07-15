# Model Context Protocol (MCP) Configuration Guide

Unlike **CLI Skills** (which are file-based prompt folders containing `SKILL.md` configurations), **Model Context Protocol (MCP)** servers are external APIs or services that require a configuration setup inside the CLI's host configuration file (e.g. `claude_desktop_config.json` or equivalent configurations).

This repository is designed to manage **CLI Skills** and does **not** install or run MCP servers.

## How to Configure MCP Servers

To use MCP servers with your favorite coding CLIs, you must configure them in their respective global JSON configuration files.

### 1. Claude Desktop / Claude Code
Add your server configuration in `~/.claude/claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "sqlite": {
      "command": "uvx",
      "args": ["mcp-server-sqlite", "--db-path", "~/my-database.db"]
    }
  }
}
```

### 2. AGY CLI
Add your server configuration inside your AGY configuration folder:

```json
{
  "mcp": {
    "servers": {
      "github": {
        "command": "npx",
        "args": ["-y", "@modelcontextprotocol/server-github"],
        "env": {
          "GITHUB_PERSONAL_ACCESS_TOKEN": "your_token_here"
        }
      }
    }
  }
}
```

Consult the documentation of the specific CLI you are using to configure Model Context Protocol (MCP) integrations.
