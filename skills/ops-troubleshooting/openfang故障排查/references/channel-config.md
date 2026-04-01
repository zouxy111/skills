# Channel Configuration Examples

This document provides detailed channel configuration examples for OpenFang.

## Core Channels

### Telegram

```toml
[channels.telegram]
enabled = true
bot_token_env = "TELEGRAM_BOT_TOKEN"

# Optional settings
allowed_users = ["123456789"]  # User IDs that can interact
allowed_chats = ["-100123456789"]  # Chat IDs
parse_mode = "Markdown"  # or "HTML"
```

Environment:
```bash
export TELEGRAM_BOT_TOKEN="123456789:ABCdefGHIjklMNOpqrsTUVwxyz"
```

### Discord

```toml
[channels.discord]
enabled = true
bot_token_env = "DISCORD_BOT_TOKEN"

# Optional settings
guild_id = "123456789012345678"
allowed_channels = ["123456789012345678"]
```

Environment:
```bash
export DISCORD_BOT_TOKEN="Bot abc123..."
```

### Slack

```toml
[channels.slack]
enabled = true
bot_token_env = "SLACK_BOT_TOKEN"
app_token_env = "SLACK_APP_TOKEN"

# Optional settings
team_id = "T0123456789"
signing_secret_env = "SLACK_SIGNING_SECRET"
```

Environment:
```bash
export SLACK_BOT_TOKEN="xoxb-..."
export SLACK_APP_TOKEN="xapp-..."
```

## Enterprise Channels

### Microsoft Teams

```toml
[channels.teams]
enabled = true
bot_id = "your-bot-id"
tenant_id = "your-tenant-id"
bot_secret_env = "TEAMS_BOT_SECRET"
```

### Google Chat

```toml
[channels.google_chat]
enabled = true
bot_token_env = "GOOGLE_CHAT_BOT_TOKEN"
credentials_path = "/path/to/credentials.json"
```

## Social Channels

### WhatsApp

```toml
[channels.whatsapp]
enabled = true
webhook_url = "https://your-domain.com/webhook/whatsapp"
phone_number_id = "your-phone-number-id"
verify_token = "your-verify-token"
```

### Twitter/X

```toml
[channels.twitter]
enabled = true
api_key_env = "TWITTER_API_KEY"
api_secret_env = "TWITTER_API_SECRET"
access_token_env = "TWITTER_ACCESS_TOKEN"
access_token_secret_env = "TWITTER_ACCESS_SECRET"
```

## Privacy Channels

### Signal

```toml
[channels.signal]
enabled = true
webhook_url = "https://your-domain.com/webhook/signal"
signal_service_env = "SIGNAL_SERVICE"
```

### Matrix

```toml
[channels.matrix]
enabled = true
homeserver = "https://matrix.org"
user_id = "@your-user:matrix.org"
access_token_env = "MATRIX_ACCESS_TOKEN"
```

## Channel-Specific Tips

### Rate Limits by Channel

| Channel | Rate Limit |
|---------|------------|
| Telegram | 30 msg/sec |
| Discord | 50 msg/sec (bulk) |
| Slack | 100 msg/min |
| WhatsApp | 1000 msg/day |

### Webhook Security

Always verify webhook signatures:

```toml
[channels.telegram]
enabled = true
bot_token_env = "TELEGRAM_BOT_TOKEN"
secret_token = "your-webhook-secret"

[channels.discord]
enabled = true
bot_token_env = "DISCORD_BOT_TOKEN"
public_key_env = "DISCORD_PUBLIC_KEY"
```

### Multiple Channel Config

```toml
# Enable multiple channels
[channels.telegram]
enabled = true
bot_token_env = "TELEGRAM_BOT_TOKEN"

[channels.discord]
enabled = true
bot_token_env = "DISCORD_BOT_TOKEN"

[channels.slack]
enabled = true
bot_token_env = "SLACK_BOT_TOKEN"
app_token_env = "SLACK_APP_TOKEN"
```
