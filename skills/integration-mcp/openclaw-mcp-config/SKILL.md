---
name: openclaw-mcp-config
description: Configure, import, audit, and repair MCP servers for OpenClaw. Use when the user asks to add MCP to OpenClaw, migrate local CLI MCP configs into OpenClaw, wire memory/search MCP servers, fix mcporter.json, validate MCP health, or replace plaintext secrets with safe env/SecretRef patterns without exposing real API keys or tokens.
---

# OpenClaw MCP Config

Use this skill when working on OpenClaw MCP wiring.

Hard rule: never print live API keys, tokens, cookies, Authorization headers, or full secret-bearing env blocks in chat output. When showing config, replace secret values with `<REDACTED>` or `${ENV_VAR}`.

## Files to inspect

- `~/.openclaw/openclaw.json`
- `~/.openclaw/workspace/config/mcporter.json`
- `~/.mcporter/mcporter.json`
- `~/config/mcporter.json`

Optional import sources for existing local tools:

- `~/.claude.json`
- `~/.claude/settings.json`
- `~/.claude/mcp.json`
- `~/.codex/config.toml`
- `~/.kimi/mcp.json`

## Default workflow

1. Inventory current MCP state.

```bash
openclaw config validate
mcporter --root ~/.openclaw/workspace list --json
openclaw gateway probe
openclaw channels status --probe
```

2. Pick the right config layer.

- OpenClaw-only MCP: edit `~/.openclaw/workspace/config/mcporter.json`
- Shared default for multiple tools: edit `~/.mcporter/mcporter.json`
- User-level fallback: edit `~/config/mcporter.json`
- OpenClaw skill loading / SecretRef / agent behavior: edit `~/.openclaw/openclaw.json`

3. Prefer importing existing CLI MCP configs when possible instead of duplicating them.

- `mcporter` default imports include: `cursor`, `claude-code`, `claude-desktop`, `codex`, `windsurf`, `opencode`, `vscode`
- `imports: []` disables all automatic imports
- Leaving `imports` unset keeps default imports enabled
- Local definitions in the active `mcporter.json` override imported servers with the same name

4. Add or fix the MCP entry using placeholders only.

5. Validate the specific server.

```bash
mcporter --root ~/.openclaw/workspace list <server-name> --schema
```

6. If OpenClaw config changed, reload the gateway.

```bash
openclaw config validate
openclaw gateway restart
```

## Safe config patterns

### Local stdio MCP

```json
{
  "mcpServers": {
    "my-server": {
      "command": "npx",
      "args": ["-y", "my-mcp-package"],
      "env": {
        "API_KEY": "${MY_SERVER_API_KEY}"
      }
    }
  }
}
```

### Streamable HTTP MCP

```json
{
  "mcpServers": {
    "my-http-server": {
      "baseUrl": "http://127.0.0.1:14242/mcp",
      "headers": {
        "APP": "OpenClaw",
        "Authorization": "Bearer ${MY_HTTP_MCP_TOKEN}"
      }
    }
  }
}
```

### SSE MCP

```json
{
  "mcpServers": {
    "my-sse-server": {
      "url": "http://127.0.0.1:8001/sse"
    }
  }
}
```

## Secret handling

- Never hardcode secrets into `SKILL.md`, examples, or chat output
- Prefer `${ENV_VAR}` or `$env:ENV_VAR` placeholders inside `mcporter.json`
- For OpenClaw-native provider or skill settings in `openclaw.json`, prefer SecretRef over plaintext when supported
- If a file already contains plaintext secrets, summarize the issue without echoing the secret value
- When you must refer to a secret-bearing file, cite the file path but redact the value
- If permissions are too loose, tighten them with `chmod 600`

## Output rules

- Summarize secret-bearing sections instead of pasting raw file contents
- Show only the minimum diff needed to explain the change
- Use placeholders in examples
- If a command output contains a secret, redact it before quoting any part of it

## Fast diagnosis

- `offline` or `connection refused`: service not running, wrong URL, or missing local binary
- `unauthorized` or `403`: missing header/token or wrong env wiring
- server missing from list: wrong config layer, watcher/restart not applied, or `imports: []` disabled imports
- imported server not winning: a local server with the same name is overriding it

## Completion checklist

- Config stored in the correct layer
- No new plaintext secret introduced
- `mcporter ... list <server> --schema` passes
- `openclaw config validate` passes when applicable
- Gateway restarted if needed
- User-facing summary contains no live secrets
