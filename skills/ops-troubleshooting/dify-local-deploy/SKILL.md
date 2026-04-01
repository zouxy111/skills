---
name: dify-local-deploy
description: Use when the user asks to locally deploy Dify / 本地部署 Dify / 自托管 Dify / 用 Docker 或 Docker Compose 跑 Dify / 在 macOS 上用 Colima 跑 Dify, or to start, stop, inspect, or troubleshoot an existing local Dify deployment. Prefer the bundled scripts for deterministic setup, especially on macOS without Docker Desktop.
---

# Dify Local Deploy

让 Codex 用**脚本优先**的方式完成 Dify 本地部署与日常运维，尽量降低模型推理负担。默认目标是：**把 Dify 跑起来并验证 `http://localhost/install` 可访问**。

## When to use
- 用户说“本地部署 Dify / 跑起 Dify / 自托管 Dify”
- 用户想用 **Docker / Docker Compose** 跑 Dify
- 用户在 **macOS** 上没有 Docker Desktop，或 Docker daemon 没启动
- 用户已经有 Dify 本地目录，但只想执行 `start / stop / status / logs`
- 用户要把这套流程复用到后续电脑上

## Default behavior
- 默认安装目录：`$HOME/dify`
- 默认代码版本：Dify GitHub **latest release tag**
- macOS 默认回退方案：**Colima + Docker CLI + Docker Compose**
- 文中的 `scripts/...` 路径都表示：**相对于当前 skill 目录执行**
- 成功后默认访问：
  - `http://localhost/install`
  - `http://localhost`

## Workflow decision tree

### 1) First-time deploy / redeploy
优先直接运行：

```bash
scripts/deploy_dify.sh
```

它会自动完成：
1. 检查 Docker / Compose
2. macOS 下必要时安装并启动 Colima
3. 获取 Dify 代码
4. 准备 `.env`
5. `docker compose up -d`
6. 等待 `/install` 页面可访问

### 2) Existing deployment day-2 ops
优先使用：

```bash
scripts/dify_ctl.sh status
scripts/dify_ctl.sh start
scripts/dify_ctl.sh stop
scripts/dify_ctl.sh restart
scripts/dify_ctl.sh logs api
```

### 3) Only customize when necessary
只有在用户明确要求时再改 `.env`，例如：
- 端口冲突
- 指定安装目录
- 指定 Dify 版本
- 需要保留现有仓库改动

## Recommended execution pattern

### First-time install (default path)
```bash
scripts/deploy_dify.sh
```

### First-time install with a custom port
```bash
EXPOSE_NGINX_PORT=8080 EXPOSE_NGINX_SSL_PORT=8443 \
scripts/deploy_dify.sh
```

### Install to a different directory
```bash
DIFY_DIR=/opt/dify \
scripts/deploy_dify.sh
```

### Pin a specific release
```bash
DIFY_TAG=1.13.0 \
scripts/deploy_dify.sh
```

## Operational rules
- **Prefer scripts over hand-written command sequences.** Small models should call the bundled scripts first.
- On **macOS**, if Docker Desktop is unavailable or the Docker daemon is unreachable, allow the script to use **Colima** unless the user explicitly forbids it.
- On **Linux**, assume Docker is already installed unless the user explicitly asks for package-manager installation.
- After a successful deploy, report:
  - Dify directory
  - init URL
  - app URL
  - `docker compose ps` result
- If `docker compose up -d` fails and host ports `80/443` may be occupied, retry with:
  - `EXPOSE_NGINX_PORT=8080`
  - `EXPOSE_NGINX_SSL_PORT=8443`
- If an existing checkout has uncommitted changes, do **not** overwrite it silently. Use a different `DIFY_DIR` or set `FORCE_CHECKOUT=1` only if the user accepts reset behavior.

## Quick reference
Read `references/quick-ops.md` only when you need:
- the env override matrix;
- example commands to copy verbatim;
- a reminder of what the scripts automate vs what still needs manual setup.

## Script inventory
- `scripts/deploy_dify.sh` — one-shot deployment / redeployment
- `scripts/dify_ctl.sh` — status/start/stop/restart/logs/urls
- `scripts/common.sh` — shared Docker/Colima/env helpers
