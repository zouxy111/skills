---
name: openclaw-troubleshooting
description: OpenClaw故障排查和问题解决技能。基于官方文档提供系统状态检查、渠道故障排除、安全审计和常见问题解决方案。
---

# OpenClaw 故障排查指南

本技能帮助用户排查OpenClaw运行中的各种问题。

## 快速诊断命令

遇到问题时，按顺序执行以下命令：

```bash
# 1. 检查系统状态
openclaw status

# 2. 检查网关状态
openclaw gateway status

# 3. 实时查看日志
openclaw logs --follow

# 4. 运行诊断检查
openclaw doctor

# 5. 检查渠道状态
openclaw channels status --probe
```

**健康基线要求：** `Runtime: running`、`RPC probe: ok`、渠道probe显示connected/ready

---

## 渠道故障排查速查表

### WhatsApp

| 症状 | 快速检查 | 修复方法 |
|------|----------|----------|
| 已连接但无DM回复 | `openclaw pairing list whatsapp` | 批准发送者或切换DM策略/允许列表 |
| 群组消息被忽略 | 检查 `requireMention` + 提及模式 | 提及机器人或放宽提及策略 |
| 随机断开/重新登录循环 | `openclaw channels status --probe` + 日志 | 重新登录并验证凭据目录 |

### Telegram

| 症状 | 快速检查 | 修复方法 |
|------|----------|----------|
| `/start` 但无回复流程 | `openclaw pairing list telegram` | 批准配对或更改DM策略 |
| 机器人在线但群组静默 | 验证提及要求和隐私模式 | 禁用隐私模式或提及机器人 |
| 发送失败显示网络错误 | 检查API调用失败的日志 | 修复DNS/IPv6/代理路由到 `api.telegram.org` |
| 允许列表阻止了你 | `openclaw security audit` + 配置允许列表 | 运行 `openclaw doctor --fix` 或使用数字发送者ID |

### Discord

| 症状 | 快速检查 | 修复方法 |
|------|----------|----------|
| 机器人在线但无公会回复 | `openclaw channels status --probe` | 允许公会/频道并验证消息内容意图 |
| 群组消息被忽略 | 检查日志中的提及门控 | 提及机器人或设置 `requireMention: false` |
| DM回复缺失 | `openclaw pairing list discord` | 批准DM配对或调整DM策略 |

### Slack

| 症状 | 快速检查 | 修复方法 |
|------|----------|----------|
| Socket模式已连接但无响应 | `openclaw channels status --probe` | 验证应用令牌 + 机器人令牌和所需范围 |
| DM被阻止 | `openclaw pairing list slack` | 批准配对或放宽DM策略 |
| 频道消息被忽略 | 检查 `groupPolicy` 和频道允许列表 | 允许频道或切换策略为 `open` |

### iMessage/BlueBubbles

| 症状 | 快速检查 | 修复方法 |
|------|----------|----------|
| 无入站事件 | 验证webhook/服务器可达性 | 修复webhook URL或服务器状态 |
| 可以发送但macOS上无接收 | 检查macOS隐私权限 | 重新授予TCC权限并重启渠道 |
| DM发送者被阻止 | `openclaw pairing list imessage/bluebubbles` | 批准配对或更新允许列表 |

### Signal

| 症状 | 快速检查 | 修复方法 |
|------|----------|----------|
| 守护进程可达但机器人静默 | `openclaw channels status --probe` | 验证 `signal-cli` 守护进程URL/账户 |
| DM被阻止 | `openclaw pairing list signal` | 批准发送者或调整DM策略 |
| 群组回复未触发 | 检查群组允许列表 + 提及模式 | 添加发送者/群组或放松门控 |

### Matrix

| 症状 | 快速检查 | 修复方法 |
|------|----------|----------|
| 已登录但忽略房间消息 | `openclaw channels status --probe` | 检查 `groupPolicy` 和房间允许列表 |
| DM不处理 | `openclaw pairing list matrix` | 批准发送者或调整DM策略 |
| 加密房间失败 | 验证加密模块 + 加密设置 | 启用加密支持并重新加入/同步房间 |

---

## 安全审计

### 快速命令

```bash
# 运行安全审计
openclaw security audit

# 深度审计
openclaw security audit --deep

# 自动修复
openclaw security audit --fix

# JSON格式输出
openclaw security audit --json
```

### 关键检查项

| checkId | 严重性 | 修复路径 |
|---------|--------|----------|
| `fs.state_dir.perms_world_writable` | 严重 | 文件系统权限 |
| `gateway.bind_no_auth` | 严重 | `gateway.bind` + `gateway.auth.*` |
| `gateway.loopback_no_auth` | 严重 | `gateway.auth.*` |
| `gateway.tailscale_funnel` | 严重 | `gateway.tailscale.mode` |
| `security.exposure.open_groups_with_elevated` | 严重 | 群组策略+工具策略 |
| `logging.redact_off` | 警告 | `logging.redactSensitive` |

### 优先处理顺序

1. 任何"开放"配置 + 启用的工具：先锁定DM/群组，再收紧工具策略
2. 公共网络暴露：立即修复
3. 浏览器控制远程暴露
4. 权限检查
5. 插件/扩展
6. 模型选择

---

## DM策略配置

### 策略类型

| 策略 | 说明 |
|------|------|
| `pairing`（默认）| 未知发送者收到配对码，需批准后才可对话 |
| `allowlist`| 未知发送者被阻止，无配对握手 |
| `open`| 允许所有人DM（需频道允许列表包含`"*"`）|
| `disabled`| 完全忽略入站DM |

### 配置示例

```json5
{
  channels: { whatsapp: { dmPolicy: "pairing" } },
}
```

### DM允许列表

- 路径：`~/.openclaw/credentials/<channel>-allowFrom.json`
- 控制谁可以直接DM机器人

### 批准配对

```bash
openclaw pairing approve <channel> <code>
```

---

## 群组安全配置

```json
{
  "channels": {
    "whatsapp": {
      "groups": {
        "*": { "requireMention": true }
      }
    }
  }
}
```

> 群组中只在被明确提及时才响应。

---

## 硬化基准配置

```json5
{
  gateway: {
    mode: "local",
    bind: "loopback",
    auth: { mode: "token", token: "replace-with-long-random-token" },
  },
  session: {
    dmScope: "per-channel-peer",
  },
  tools: {
    profile: "messaging",
    deny: ["group:automation", "group:runtime", "group:fs", "sessions_spawn", "sessions_send"],
    fs: { workspaceOnly: true },
    exec: { security: "deny", ask: "always" },
    elevated: { enabled: false },
  },
  channels: {
    whatsapp: { dmPolicy: "pairing", groups: { "*": { requireMention: true } } },
  },
}
```

此配置保持网关本地隔离，隔离DM，并默认禁用控制平面/运行时工具。

---

## 升级问题

升级后如果遇到问题：

```bash
# 检查设备列表
openclaw devices list

# 检查配对状态
openclaw pairing list --channel <channel>

# 查看日志
openclaw logs --follow

# 运行诊断
openclaw doctor
```

---

## 日志记录

查看详细日志：

```bash
# 实时日志
openclaw logs --follow

# 查看特定级别
openclaw logs --level debug
```

---

## 常见问题

### 1. 机器人不响应消息

1. 运行 `openclaw status` 检查运行状态
2. 运行 `openclaw channels status --probe` 检查渠道连接
3. 检查 `openclaw pairing list <channel>` 确认发送者已配对
4. 查看 `openclaw logs --follow` 获取详细日志

### 2. DM被阻止

- 检查DM策略设置
- 运行 `openclaw pairing list <channel>` 查看配对状态
- 使用 `openclaw pairing approve <channel> <code>` 批准发送者

### 3. 群组消息被忽略

- 确认群组在允许列表中
- 检查是否需要提及机器人 (`requireMention`)
- 验证隐私模式设置

### 4. 发送失败

- 检查网络连接
- 查看日志中的具体错误信息
- 验证API凭据是否有效

### 5. 安全警告

- 运行 `openclaw security audit` 查看所有安全问题
- 使用 `openclaw security audit --fix` 自动修复
- 优先处理严重性为"严重"的问题

---

## 官方文档链接

- 官方文档：https://docs.openclaw.ai/
- GitHub仓库：https://github.com/openclaw/openclaw
- 安全指南：https://docs.openclaw.ai/gateway/security
- 渠道故障排除：https://docs.openclaw.ai/channels/troubleshooting
