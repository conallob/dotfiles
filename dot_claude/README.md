# Claude Configuration

This directory contains unified configuration for both **Claude Code** (CLI) and **Claude Desktop** (GUI application).

## Configuration Files

### Main Configurations

| File | Purpose | Used By |
|------|---------|---------|
| `config.json.tmpl` | MCP servers + LSP configuration | Claude Code (CLI) |
| `modify_settings.json.tmpl` | Basic CLI settings (modify script: manages only `enabledPlugins`, `extraKnownMarketplaces`, `env` and some `hooks`) | Claude Code (CLI) |
| `plugins/config.json.tmpl` | Plugin-specific settings | Claude Code plugins |
| `../Library/.../modify_private_claude_desktop_config.json.tmpl` | MCP server configuration (modify script: manages only `mcpServers`) | Claude Desktop (GUI) |

### `settings.json` is managed in part

Claude Code rewrites `~/.claude/settings.json` itself (permissions, plugins it installs, `/config` changes), so `modify_settings.json.tmpl` is a [chezmoi modify script](https://www.chezmoi.io/user-guide/manage-different-types-of-file/#manage-part-but-not-all-of-a-file) and not a whole-file template. A whole-file template made `chezmoi apply` stop with "`.claude/settings.json` has changed since chezmoi last wrote it?" whenever the app had edited the file. The script merges into the live file:

- `enabledPlugins`, `extraKnownMarketplaces` and `env`: the managed entries are merged over the live ones. A managed entry wins on conflict; entries added by hand or by the app are kept.
- `hooks`: each event the script lists is replaced by the managed list; other events are kept.
- `$schema` and `alwaysThinkingEnabled`: set only when the file has no value, so a change made in the app sticks.
- Everything else (`permissions`, `model`, ...) is left as the app wrote it.

Removing an entry from the script does not remove it from the live file. To retire a plugin or marketplace, add its key to `RETIRED_PLUGINS` or `RETIRED_MARKETPLACES` at the top of the script; those keys are deleted from the live file on every apply. An existing file that is not valid JSON makes `chezmoi apply` fail rather than overwrite it.

Preview with `chezmoi diff ~/.claude/settings.json`, or the full result with `chezmoi cat ~/.claude/settings.json`.

### Shared MCP Server Templates

| File | Description |
|------|-------------|
| `mcp-servers-personal.json.tmpl` | Personal & third-party MCP servers (always included) |
| `mcp-servers-work.json.tmpl` | Work-specific MCP servers (included when `isWorkAccount` is true) |

### Skill Marketplace Templates

The `extraKnownMarketplaces` block in `modify_settings.json.tmpl` is assembled from two partials, the same way the MCP servers are:

| File | Description |
|------|-------------|
| `skill-marketplaces-common.json.tmpl` | Marketplaces for every machine (`conall` (`conallob/dotfiles`), `conallob`, `o11y-analysis-tools`, `ponytail`, `superpowers`, `obsidian`, `beads`) |
| `skill-marketplaces-work.json.tmpl` | Work-account marketplaces (included when `isWorkAccount` is true): `andromeda` (`andromeda-ai/ai-skills`) |

The key of each entry is the marketplace name, which is also the suffix used in `enabledPlugins` (`<plugin>@<marketplace>`). It normally matches the `name` in the marketplace's `.claude-plugin/marketplace.json`; the work marketplace is keyed `andromeda`, so set `name` to `andromeda` in `andromeda-ai/ai-skills` as well (it is currently `andromeda-ai-skills`). Registering a marketplace does not enable any of its plugins; add those to `enabledPlugins` separately.

## Architecture

The configuration uses a **unified template approach** where MCP server definitions are maintained once and shared across both Claude Code and Claude Desktop:

```
┌─────────────────────────────────────────────────────────┐
│         Shared MCP Server Definitions                   │
├─────────────────────────────────────────────────────────┤
│  • mcp-servers-personal.json.tmpl                       │
│    - ssh-wingman (local)                                │
│    - toshl (local, migrating to HTTP)                   │
│    - jetkvm (local, migrating to HTTP)                  │
│    - omnifocus-remote                                   │
│    - obsidian-multiverse                                │
│    - radar-conall                                       │
│    - radar                                              │
│    - superlogical                                       │
│                                                         │
│  • mcp-servers-work.json.tmpl (conditional)            │
│    - incidentio                                         │
│    - GitLab                                             │
└─────────────────────────────────────────────────────────┘
                        │
        ┌───────────────┴───────────────┐
        │                               │
        ▼                               ▼
┌──────────────────┐          ┌──────────────────────┐
│  Claude Code     │          │  Claude Desktop      │
│  config.json     │          │  claude_desktop_     │
│                  │          │  config.json         │
├──────────────────┤          ├──────────────────────┤
│  mcpServers: {   │          │  mcpServers: {       │
│    {{personal}}  │          │    {{personal}}      │
│    {{work}}      │          │    {{work}}          │
│  }               │          │  }                   │
└──────────────────┘          └──────────────────────┘
```

## MCP Server Definitions

### Personal Servers (Always Included)

Only authenticated HTTP servers are tracked here (OAuth2, handled by Claude Code on first use), except `ssh-wingman` (intentionally local-only), and `toshl` and `jetkvm` (local, migrating to HTTP).

- **ssh-wingman**: SSH session management (local)
- **toshl**: Toshl finance data (local, 1Password token)
- **jetkvm**: JetKVM devices (local, 1Password credentials)
- **omnifocus-remote**: OmniFocus task management
- **obsidian-multiverse**: Obsidian vault
- **radar-conall**, **radar**: Radar (read-only)
- **superlogical**: Superlogical community MCP

### Work Servers (Included when `isWorkAccount` is true)

- **incidentio**: Incident.io integration with 1Password API key
- **GitLab**: GitLab MCP HTTP integration

## LSP (Language Server Protocol) Configuration

Claude Code v2.0.74+ includes LSP support. The configuration uses the same language servers installed for Vim, providing consistent IDE features across both editors.

### Configured Language Servers

| Language Server | Languages | Features |
|----------------|-----------|----------|
| **gopls** | Go | Code completion, go-to-definition, diagnostics, refactoring |
| **basedpyright** | Python | Type checking, completion, diagnostics |
| **marksman** | Markdown | Completion, navigation, diagnostics |
| **yaml-language-server** | YAML | Schema validation, completion (GitHub Actions, GitLab CI, Docker Compose) |
| **texlab** | LaTeX, BibTeX | Completion, build support, navigation |
| **typescript-language-server** | TypeScript, JavaScript | Full TS/JS support, JSX/TSX |
| **vscode-json-language-server** | JSON, JSONC | Schema validation, completion |
| **bash-language-server** | Bash, Shell | Completion, diagnostics, shellcheck integration |

### LSP Features

- **Code Completion**: Intelligent suggestions based on context
- **Go to Definition**: Navigate to symbol definitions
- **Find References**: Find all usages of a symbol
- **Diagnostics**: Real-time error and warning detection
- **Hover Documentation**: View documentation on hover
- **Code Actions**: Quick fixes and refactoring suggestions
- **Formatting**: Auto-format on save

### Configuration Details

The LSP configuration in `config.json.tmpl` includes:

- **Root Pattern Detection**: Automatically detects project roots (e.g., `go.mod`, `package.json`, `.git`)
- **File Type Association**: Maps file extensions to appropriate language servers
- **Server-Specific Settings**: Optimized settings for each language server
- **YAML Schema Integration**: Automatic schema validation for GitHub Actions, GitLab CI, and Docker Compose files

### Installation

All language servers are installed via Homebrew (see Brewfile):

```bash
brew install gopls basedpyright marksman yaml-language-server texlab \
             typescript-language-server vscode-langservers-extracted \
             bash-language-server
```

Or install all dependencies at once:

```bash
brew bundle install
```

## Template Logic

### Conditional Inclusion

Work servers are only included when `isWorkAccount` is true — a `.chezmoitemplates/isWorkAccount` partial (read via `includeTemplate "isWorkAccount" .`, since `.chezmoidata.*` files don't support `.tmpl` templating) computed by checking whether the hostname starts with `andromeda` (case-insensitive):

```go
{{- if eq (includeTemplate "isWorkAccount" .) "true" }}
  // work servers included
{{- end }}
```

### Comma Handling

The templates use conditional comma insertion to ensure valid JSON:

```go
{{- includeTemplate "mcp-servers-personal.json.tmpl" . -}}
{{- if eq (includeTemplate "isWorkAccount" .) "true" }},{{ end -}}
{{- includeTemplate "mcp-servers-work.json.tmpl" . -}}
```

This ensures:
- **Personal only** (`isWorkAccount` is false): No trailing comma → Valid JSON ✓
- **Personal + Work** (`isWorkAccount` is true): Comma between them → Valid JSON ✓

## Adding New MCP Servers

### Personal Server

Edit `mcp-servers-personal.json.tmpl`:

```json
"new-server": {
  "command": "/path/to/command",
  "args": ["arg1", "arg2"],
  "env": {
    "API_KEY": "{{ (onepasswordDetailsFields \"item-id\").credential.value }}"
  }
},
```

**Note**: Do NOT add a trailing comma after the last server (superlogical).

### Work Server

Edit `mcp-servers-work.json.tmpl`:

```json
{{- if eq (includeTemplate "isWorkAccount" .) "true" }}
"new-work-server": {
  "command": "/path/to/command"
},
"existing-work-servers": {
  ...
}
{{- end }}
```

**Note**: Do NOT add a trailing comma after the last work server.

## 1Password Integration

MCP servers that require API keys use 1Password integration:

```json
"env": {
  "API_KEY": "{{ (onepasswordDetailsFields \"op-item-id\").credential.value }}"
}
```

To find the 1Password item ID:
```bash
op item list
op item get "Item Name" --format json
```

## Testing Configuration

### Validate JSON Templates

```bash
# Test Claude Code config
chezmoi execute-template < dot_claude/config.json.tmpl | jq .

# Test Claude Desktop config. This is a modify script, so execute-template
# renders a shell script, not JSON; use chezmoi cat to see the merged result
# for the live file.
chezmoi cat ~/Library/Application\ Support/Claude/claude_desktop_config.json | jq .
```

### Apply Configuration

```bash
# Preview changes
chezmoi diff ~/.claude/config.json
chezmoi diff ~/Library/Application\ Support/Claude/claude_desktop_config.json

# Apply
chezmoi apply
```

## Troubleshooting

### Invalid JSON Error

If you get JSON parsing errors:
1. Check for trailing commas in the templates
2. Validate with `jq`:
   ```bash
   chezmoi execute-template < dot_claude/config.json.tmpl | jq .
   ```
3. Common issues:
   - Trailing comma when work servers are empty
   - Missing comma between personal and work servers
   - Unclosed braces or brackets

### MCP Server Not Loading

1. Check if the server command exists:
   ```bash
   which mcp-omnifocus
   ls -la /opt/homebrew/bin/mcp-*
   ```

2. Verify 1Password CLI authentication:
   ```bash
   op account list
   op read "op://Private/Item/field"
   ```

3. Check Claude logs:
   - **Claude Code**: Check terminal output
   - **Claude Desktop**: Check Console.app for "Claude" process

### Work Servers Not Appearing

Verify `isWorkAccount` resolves as expected:
```bash
hostname
chezmoi execute-template '{{ includeTemplate "isWorkAccount" . }}'
```

`isWorkAccount` is true when the hostname starts with `andromeda` (case-insensitive). If it should be true but isn't, check the hostname or update the prefix check in `.chezmoitemplates/isWorkAccount`.

## File Locations After Applying

| Template | Deployed To |
|----------|------------|
| `dot_claude/config.json.tmpl` | `~/.claude/config.json` |
| `dot_claude/settings.json.tmpl` | `~/.claude/settings.json` |
| `dot_claude/plugins/config.json.tmpl` | `~/.claude/plugins/config.json` |
| `Library/.../modify_private_claude_desktop_config.json.tmpl` | `~/Library/Application Support/Claude/claude_desktop_config.json` (only the `mcpServers` key is managed) |

## References

- [Claude Code Documentation](https://github.com/anthropics/claude-code)
- [MCP Server Documentation](https://modelcontextprotocol.io/)
- [Chezmoi Templating](https://www.chezmoi.io/user-guide/templating/)
- [1Password CLI Integration](https://developer.1password.com/docs/cli/)
