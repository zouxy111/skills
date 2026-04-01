---
name: openfang故障排查
description: This skill should be used when the user asks to "troubleshoot OpenFang", "fix OpenFang issues", "OpenFang not working", "OpenFang error", "OpenFang installation problem", "OpenFang configuration issue", "OpenFang daemon not starting", "OpenFang API error", "OpenFang channel not working", "OpenFang LLM provider issue", "OpenFang agent stuck", "OpenFang performance problem", "OpenFang故障排查", "OpenFang问题", "OpenFang安装问题", "OpenFang配置问题", or needs help with OpenFang diagnostics, debugging, or FAQs.
version: 0.1.0
---

# OpenFang 故障排查

This skill provides comprehensive troubleshooting guidance for the OpenFang Agent Operating System.

## Overview

OpenFang is an open-source Agent Operating System built in Rust. When issues arise, use this skill to diagnose and resolve common problems across installation, configuration, LLM providers, channels, agents, and API components.

## Quick Diagnostics

Run the built-in diagnostic tool first when troubleshooting any OpenFang issue:

```bash
openfang doctor
```

The doctor command checks:
- Configuration file validity
- API keys presence
- Database access
- Daemon status
- Port availability
- Tool dependencies

Check daemon status:

```bash
openfang status
```

Verify health via API:

```bash
curl http://127.0.0.1:4200/api/health
curl http://127.0.0.1:4200/api/health/detail
```

View logs with different verbosity levels:

```bash
RUST_LOG=info openfang start    # Default logging
RUST_LOG=debug openfang start   # Verbose debugging
```

## Common Issues by Category

### Installation Issues

**`cargo install` fails with compilation errors**
- Cause: Rust toolchain too old or missing system dependencies
- Fix: Update Rust toolchain to 1.75+
  ```bash
  rustup update stable
  rustup default stable
  rustc --version
  ```
- On Linux, install system dependencies:
  ```bash
  # Debian/Ubuntu
  sudo apt install pkg-config libssl-dev libsqlite3-dev
  # Fedora
  sudo dnf install openssl-devel sqlite-devel
  ```

**`openfang` command not found after install**
- Cause: Binary not in PATH
- Fix: Add to PATH
  ```bash
  export PATH="$HOME/.cargo/bin:$PATH"
  ```

**Docker container won't start**
- Common causes:
  - No API key: `docker run -e GROQ_API_KEY=... ghcr.io/RightNow-AI/openfang`
  - Port in use: Change port mapping `-p 3001:4200`
  - Permission denied on volume mount

### Configuration Issues

**"Config file not found"**
- Fix: Run `openfang init` to create `~/.openfang/config.toml`

**"Missing API key" warnings**
- Fix: Set at least one provider key:
  ```bash
  export GROQ_API_KEY="gsk_..."        # Groq (free tier)
  export ANTHROPIC_API_KEY="sk-ant-..."
  export OPENAI_API_KEY="sk-..."
  ```

**Config validation errors**
- Run: `openfang config show`
- Common issues: malformed TOML syntax, invalid port numbers (must be 1-65535), missing required fields

**"Port already in use"**
- Find process: `lsof -i :4200` (Linux/macOS) or `netstat -aon | findstr :4200` (Windows)
- Kill process or change port in config

### LLM Provider Issues

**"Authentication failed" / 401 errors**
- Causes: API key not set, incorrect, expired, or wrong env var name
- Verify: `echo $GROQ_API_KEY`
- Test: `curl http://127.0.0.1:4200/api/providers/groq/test -X POST`

**"Rate limited" / 429 errors**
- The driver automatically retries with exponential backoff
- Reduce `max_llm_tokens_per_hour` in agent capabilities
- Switch to a different provider

**Slow responses**
- Possible causes: Provider API latency, large context window, complex tool chains
- Fix: Use faster models per-agent
  ```toml
  [model]
  provider = "groq"
  model = "llama-3.1-8b-instant"
  ```

**"Model not found"**
- Check available models:
  ```bash
  curl http://127.0.0.1:4200/api/models
  curl http://127.0.0.1:4200/api/models/aliases
  ```

**Ollama / local models not connecting**
- Ensure local server is running:
  ```bash
  ollama serve           # Default: http://localhost:11434
  python -m vllm.entrypoints.openai.api_server --model ...
  ```

### Channel Issues

**Telegram bot not responding**
Checklist:
1. Bot token is correct
2. Bot has been started (send `/start` in Telegram)
3. If `allowed_users` is set, your Telegram user ID is in the list
4. Check logs for "Telegram adapter" messages

**Discord bot offline**
Checklist:
1. Bot token is correct
2. **Message Content Intent** is enabled in Discord Developer Portal
3. Bot has been invited to the server
4. Check Gateway connection in logs

**Slack bot not receiving messages**
Checklist:
1. Both `SLACK_BOT_TOKEN` (xoxb-) and `SLACK_APP_TOKEN` (xapp-) are set
2. Socket Mode is enabled in Slack app settings
3. Required scopes: `chat:write`, `app_mentions:read`, `im:history`, `im:read`, `im:write`

**Webhook-based channels (WhatsApp, LINE, Viber)**
Checklist:
1. Server is publicly accessible (or use ngrok)
2. Webhook URL correctly configured in platform dashboard
3. Webhook port is open
4. Verify token matches

### Agent Issues

**Agent stuck in a loop**
- Automatic protection:
  - Warn at 3 identical tool calls
  - Block at 5 identical tool calls
  - Circuit breaker at 30 blocked calls
- Manual fix:
  ```bash
  curl -X POST http://127.0.0.1:4200/api/agents/{id}/stop
  ```
- Or via chat command: `/stop`

**Agent running out of context**
- Compact the session:
  ```bash
  curl -X POST http://127.0.0.1:4200/api/agents/{id}/session/compact
  ```
- Or via chat command: `/compact`

**Agent not using tools**
- Check agent's manifest:
  ```toml
  [capabilities]
  tools = ["file_read", "web_fetch", "shell_exec"]
  # OR
  tools = ["*"]  # Grant all tools (use with caution)
  ```

**"Permission denied" errors**
- Add required capability to agent manifest:
  - `tools = [...]` for tool access
  - `network = ["*"]` for network access
  - `memory_write = ["self.*"]` for memory writes
  - `shell = ["*"]` for shell commands

**Agent spawning fails**
Check:
1. TOML manifest is valid: `openfang agent spawn --dry-run manifest.toml`
2. LLM provider is configured with valid key
3. Model specified in manifest exists

### API Issues

**401 Unauthorized**
- Include the Bearer token:
  ```bash
  curl -H "Authorization: Bearer your-api-key" http://127.0.0.1:4200/api/agents
  ```

**429 Too Many Requests**
- Wait for the `Retry-After` period
- Or increase rate limits in config:
  ```toml
  [api]
  rate_limit_per_second = 20
  ```

**CORS errors from browser**
- Add origin to CORS config:
  ```toml
  [api]
  cors_origins = ["http://localhost:5173", "https://your-app.com"]
  ```

**WebSocket disconnects**
- Possible causes: Idle timeout, network interruption, agent crashed
- Implement reconnection logic with exponential backoff on client side

**OpenAI-compatible API not working**
Checklist:
1. Use `POST /v1/chat/completions`
2. Set model to `openfang:agent-name`
3. Streaming: set `"stream": true`
4. Images: use `image_url` with `data:image/png;base64,...` format

### Desktop App Issues

**App won't start**
Checklist:
1. Only one instance can run at a time
2. Check if daemon is already running on same ports
3. Try deleting `~/.openfang/daemon.json` and restarting

**White/blank screen**
- Cause: Embedded API server hasn't started yet
- Fix: Wait a few seconds, check logs for server startup errors

**System tray icon missing**
- Linux: Requires `libappindicator` on GNOME
- macOS: Should work out of the box
- Windows: Check notification area settings

## Performance Optimization

**High memory usage**
- Reduce concurrent agents
- Use session compaction
- Use smaller models (Llama 8B instead of 70B)
- Clear old sessions: `DELETE /api/sessions/{id}`

**Slow startup**
- Normal: <200ms for kernel, ~1-2s with channel adapters
- If slower: Check database size, reduce enabled channels, check network

**High CPU usage**
- Possible causes:
  - WASM sandbox execution
  - Multiple agents running simultaneously
  - Channel adapters reconnecting

## Frequently Asked Questions

### How do I switch the default LLM provider?

```toml
[default_model]
provider = "groq"
model = "llama-3.3-70b-versatile"
api_key_env = "GROQ_API_KEY"
```

### Can I use multiple providers simultaneously?

Yes. Each agent can use a different provider via its manifest `[model]` section.

### How do I add a new channel?

1. Add channel config to `~/.openfang/config.toml` under `[channels]`
2. Set required environment variables (tokens, secrets)
3. Restart the daemon

### How do I update OpenFang?

```bash
# From source
cd openfang && git pull && cargo install --path crates/openfang-cli

# Docker
docker pull ghcr.io/RightNow-AI/openfang:latest
```

### Is my data sent to the cloud?

Only LLM API calls go to provider servers. All agent data, memory, sessions, and configuration are stored locally in SQLite (`~/.openfang/data/openfang.db`).

### How do I back up my data?

Back up these files:
- `~/.openfang/config.toml`
- `~/.openfang/data/openfang.db`
- `~/.openfang/skills/`

### How do I reset everything?

```bash
rm -rf ~/.openfang
openfang init
```

### Can I run OpenFang without internet?

Yes, using local LLM providers:
```toml
[default_model]
provider = "ollama"
model = "llama3.2"
```

## System Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| RAM | 128 MB | 512 MB |
| Disk | 50 MB | 500 MB |
| CPU | Any x86_64/ARM64 | 2+ cores |
| OS | Linux, macOS, Windows | Any |
| Rust | 1.75+ | Latest stable |

## Additional Resources

### Reference Files

For detailed information on specific topics, consult:
- **`references/troubleshooting-detailed.md`** - Extended troubleshooting scenarios
- **`references/channel-config.md`** - Channel configuration examples
- **`references/agent-manifest.md`** - Agent manifest reference

### Example Commands

Working examples in `examples/`:
- **`examples/diagnostic-check.sh`** - Complete diagnostic workflow
- **`examples/config-example.toml`** - Configuration file examples
- **`examples/agent-manifest.toml`** - Agent manifest templates
