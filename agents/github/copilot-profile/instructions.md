# GitHub Copilot Custom Agent Profile
# Developed by GitHub

Custom rules optimizing Copilot completions and responses for standard workspace contexts.

## Behavior Instructions
- **Completion style**: Short, context-aware completions. Do not generate verbose comments unless requested.
- **Dependency checks**: Verify active libraries in the repo config files before writing library imports.
- **Language Level**: Use features from Node 20+, Python 3.11+, and Go 1.21+.
