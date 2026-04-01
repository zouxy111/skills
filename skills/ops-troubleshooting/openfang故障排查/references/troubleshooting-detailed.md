# OpenFang Troubleshooting - Detailed Scenarios

This document provides extended troubleshooting scenarios for OpenFang.

## Extended Installation Troubleshooting

### Rust Toolchain Issues

When `cargo install` fails:

1. Verify Rust version:
   ```bash
   rustc --version
   # Must be 1.75 or higher
   ```

2. Ensure stable toolchain is default:
   ```bash
   rustup default stable
   rustup update stable
   ```

3. Clean cargo cache if needed:
   ```bash
   cargo clean
   ```

4. Check for missing system libraries:
   - Ubuntu/Debian: `sudo apt install build-essential pkg-config libssl-dev libsqlite3-dev`
   - Fedora: `sudo dnf install gcc openssl-devel sqlite-devel`
   - macOS: `xcode-select --install`

### Docker Specific Issues

#### Port Conflicts

If port 4200 is already in use:
```bash
# Find what's using the port
lsof -i :4200

# Use different port
docker run -p 3000:4200 -e GROQ_API_KEY=... ghcr.io/RightNow-AI/openfang
```

#### Volume Permissions

Fix permission issues:
```bash
# Create directory first
mkdir -p ~/.openfang/data
docker run -v ~/.openfang:/data ghcr.io/RightNow-AI/openfang
```

#### Network Issues

If Docker cannot reach the internet:
```bash
# Check Docker network
docker network ls

# Recreate network
docker network create openfang-network
```

## Extended Configuration Troubleshooting

### Config File Format

A valid `~/.openfang/config.toml` example:

```toml
# API Configuration
[api]
host = "127.0.0.1"
port = 4200
cors_origins = ["http://localhost:5173"]

# Default Model
[default_model]
provider = "groq"
model = "llama-3.3-70b-versatile"
api_key_env = "GROQ_API_KEY"

# Channels
[channels.telegram]
enabled = true
bot_token_env = "TELEGRAM_BOT_TOKEN"

[channels.discord]
enabled = true
bot_token_env = "DISCORD_BOT_TOKEN"

# Security
[security]
api_key = "your-secret-key"
```

### Environment Variables

Common environment variables:
- `GROQ_API_KEY` - Groq provider
- `ANTHROPIC_API_KEY` - Anthropic (Claude)
- `OPENAI_API_KEY` - OpenAI
- `TELEGRAM_BOT_TOKEN` - Telegram
- `DISCORD_BOT_TOKEN` - Discord
- `SLACK_BOT_TOKEN` - Slack
- `SLACK_APP_TOKEN` - Slack

## Extended LLM Provider Troubleshooting

### Provider Comparison

| Provider | Free Tier | Speed | Models |
|----------|-----------|-------|--------|
| Groq | Yes (limited) | Very Fast | Llama, Mixtral |
| OpenRouter | Yes (varies) | Varies | Many |
| Ollama | Local | Depends on hardware | Many |
| Anthropic | No | Fast | Claude |

### Model Selection Guide

**For fast responses:**
- `groq` + `llama-3.1-8b-instant`
- `groq` + `mixtral-8x7b-32768`

**For reasoning:**
- `anthropic` + `claude-3-5-sonnet-20241022`
- `openrouter` + `deepseek/deepseek-r1`

**For local deployment:**
- `ollama` + `llama3.2`
- `ollama` + `qwen2.5`

### Rate Limit Handling

Implement custom rate limiting in your agent:

```toml
[capabilities]
max_llm_tokens_per_hour = 100000
rate_limit_per_minute = 20
```

## Extended Channel Troubleshooting

### Telegram Deep Dive

1. Create bot via @BotFather
2. Get API token
3. Set webhook (if needed):
   ```
   https://api.telegram.org/bot<TOKEN>/setWebhook?url=<YOUR_URL>
   ```
4. Add bot to channel/group as admin

### Discord Deep Dive

1. Create application at Discord Developer Portal
2. Enable Message Content Intent in Bot section
3. Generate invite link with scopes: `bot`, `applications.commands`
4. Required permissions: `Send Messages`, `Read Message History`

### Slack Deep Dive

1. Create Slack App
2. Enable Socket Mode
3. Subscribe to events:
   - `app_mentions`
   - `message.channels`
   - `message.im`
4. Install to workspace

## Extended Agent Troubleshooting

### Debug Agent Behavior

Enable debug logging for specific agent:
```bash
RUST_LOG=debug openfang start 2>&1 | grep agent-name
```

### Memory Issues

Check SQLite database size:
```bash
ls -lh ~/.openfang/data/openfang.db
```

Vacuum database:
```bash
sqlite3 ~/.openfang/data/openfang.db "VACUUM;"
```

### Session Management

List sessions:
```bash
curl http://127.0.0.1:4200/api/sessions
```

Delete old session:
```bash
curl -X DELETE http://127.0.0.1:4200/api/sessions/{session_id}
```

## Security Troubleshooting

### API Key Management

Rotate API keys regularly:
```bash
# Set new key
export OPENAI_API_KEY="sk-new-key..."

# Verify
curl http://127.0.0.1:4200/api/providers/openai/test -X POST
```

### SSL/TLS Issues

If using custom certificates:
```toml
[api]
tls_cert = "/path/to/cert.pem"
tls_key = "/path/to/key.pem"
```

## Recovery Procedures

### Complete Reset

```bash
# Stop daemon
openfang stop

# Backup data
cp -r ~/.openfang ~/.openfang.backup

# Remove data
rm -rf ~/.openfang

# Reinitialize
openfang init

# Restore config (review before)
cp ~/.openfang.backup/config.toml ~/.openfang/

# Start
openfang start
```

### Database Recovery

If database is corrupted:
```bash
# Backup
cp ~/.openfang/data/openfang.db ~/.openfang/data/openfang.db.broken

# Create new database
openfang init

# (May need to manually restore data)
```
