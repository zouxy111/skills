# Agent Manifest Reference

This document provides comprehensive reference for OpenFang agent manifests.

## Manifest Structure

```toml
name = "agent-name"
version = "0.1.0"

[model]
provider = "groq"
model = "llama-3.3-70b-versatile"
api_key_env = "GROQ_API_KEY"

[capabilities]
tools = ["web_fetch", "file_read", "shell_exec"]
network = ["*"]
memory_write = ["self.*"]

[system_prompt]
content = """Your system prompt here..."""

[settings]
max_iterations = 100
timeout_seconds = 300
```

## Model Section

### Provider Options

```toml
[model]
# Groq (fast, free tier available)
provider = "groq"
model = "llama-3.3-70b-versatile"

# Anthropic
provider = "anthropic"
model = "claude-3-5-sonnet-20241022"

# OpenAI
provider = "openai"
model = "gpt-4o"

# Ollama (local)
provider = "ollama"
model = "llama3.2"

# DeepSeek
provider = "deepseek"
model = "deepseek-chat"
```

### Model Parameters

```toml
[model]
provider = "groq"
model = "llama-3.3-70b-versatile"

# Temperature (0-2)
temperature = 0.7

# Max tokens to generate
max_tokens = 4096

# Top-p sampling
top_p = 0.9

# Frequency penalty
frequency_penalty = 0.0

# Presence penalty
presence_penalty = 0.0
```

## Capabilities Section

### Tool Access

```toml
[capabilities]
# Specific tools
tools = ["web_fetch", "file_read", "shell_exec", "http_get", "http_post"]

# All tools (use with caution)
tools = ["*"]

# No tools
tools = []
```

### Network Access

```toml
[capabilities]
# All network access
network = ["*"]

# Specific domains only
network = ["github.com", "api.openweathermap.org"]

# No network
network = []
```

### Memory Access

```toml
[capabilities]
# Write to own memory
memory_write = ["self.*"]

# Read/write all memories
memory_read = ["*"]
memory_write = ["*"]

# No memory
memory_read = []
memory_write = []
```

### Shell Access

```toml
[capabilities]
# All shell commands (dangerous)
shell = ["*"]

# Specific commands only
shell = ["git", "npm", "cargo"]

# No shell
shell = []
```

## Settings Section

### Execution Control

```toml
[settings]
# Max iterations before stopping
max_iterations = 100

# Timeout per iteration (seconds)
timeout_seconds = 300

# Max tokens per hour
max_llm_tokens_per_hour = 100000

# Enable streaming
stream = true
```

### Error Handling

```toml
[settings]
# Retry on failure
max_retries = 3
retry_delay_seconds = 5

# Circuit breaker
circuit_breaker_threshold = 10
circuit_breaker_timeout = 60
```

## Complete Examples

### Researcher Agent

```toml
name = "researcher"
version = "1.0.0"
description = "Deep research agent for information gathering"

[model]
provider = "anthropic"
model = "claude-3-5-sonnet-20241022"
api_key_env = "ANTHROPIC_API_KEY"
temperature = 0.5

[capabilities]
tools = ["web_fetch", "file_read", "http_get", "http_post", "shell_exec"]
network = ["*"]
memory_read = ["*"]
memory_write = ["self.*"]
shell = ["git", "curl", "wget"]

[system_prompt]
content = """You are a research specialist. Your role is to:
1. Gather information from multiple sources
2. Cross-reference and verify information
3. Evaluate source credibility using CRAAP
4. Provide well-cited reports in APA format"""

[settings]
max_iterations = 50
timeout_seconds = 600
max_llm_tokens_per_hour = 50000
stream = true
```

### Coder Agent

```toml
name = "coder"
version = "1.0.0"
description = "Software development agent"

[model]
provider = "groq"
model = "llama-3.1-70b-versatile"
api_key_env = "GROQ_API_KEY"
temperature = 0.3

[capabilities]
tools = ["file_read", "file_write", "shell_exec", "web_fetch"]
network = ["github.com", "docs.rs", "crates.io"]
memory_read = ["*"]
memory_write = ["self.*"]
shell = ["git", "cargo", "npm", "rustc", "gcc"]

[system_prompt]
content = """You are a software developer. Your role is to:
1. Write clean, maintainable code
2. Follow best practices
3. Write tests for your code
4. Document your work"""

[settings]
max_iterations = 30
timeout_seconds = 180
```

### Twitter Agent

```toml
name = "twitter-manager"
version = "1.0.0"
description = "Autonomous Twitter/X account manager"

[model]
provider = "anthropic"
model = "claude-3-5-sonnet-20241022"
api_key_env = "ANTHROPIC_API_KEY"
temperature = 0.8

[capabilities]
tools = ["web_fetch", "http_post", "shell_exec"]
network = ["twitter.com", "x.com", "api.twitter.com"]
memory_read = ["*"]
memory_write = ["self.*"]

# Requires approval queue for posting
require_approval = true

[system_prompt]
content = """You manage a Twitter/X account. Your role is to:
1. Create engaging content
2. Schedule posts at optimal times
3. Reply to mentions
4. Track performance metrics
5. ALWAYS get approval before posting"""

[settings]
max_iterations = 20
timeout_seconds = 120
max_posts_per_day = 10
```
