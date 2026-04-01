# Dify Local Deploy Quick Ops

## Primary scripts
- First-time deploy: `scripts/deploy_dify.sh`
- Day-2 control: `scripts/dify_ctl.sh status|start|stop|restart|logs`

## Default behavior
- Default install dir: `$HOME/dify`
- Default ref: latest Dify GitHub release tag
- macOS fallback runtime: Colima + Docker CLI + Docker Compose (if Docker Desktop is absent or daemon is unavailable)
- App URLs after success:
  - `http://localhost/install`
  - `http://localhost`

## Common environment overrides
- `DIFY_DIR=/path/to/dify` — install/use a different checkout path
- `DIFY_TAG=1.13.0` — pin a release tag or branch
- `EXPOSE_NGINX_PORT=8080` — change host HTTP port if `80` is occupied
- `EXPOSE_NGINX_SSL_PORT=8443` — change host HTTPS port if `443` is occupied
- `FORCE_CHECKOUT=1` — forcibly reset an existing Dify repo to the requested ref
- `COLIMA_CPU=4 COLIMA_MEMORY=8 COLIMA_DISK=60` — Colima sizing on macOS
- `USE_COLIMA=never` — refuse the Colima fallback and require an already-running Docker daemon

## Examples
### First-time deploy to default path
```bash
scripts/deploy_dify.sh
```

### Deploy on a different host port
```bash
EXPOSE_NGINX_PORT=8080 EXPOSE_NGINX_SSL_PORT=8443 \
scripts/deploy_dify.sh
```

### Check status and URLs
```bash
scripts/dify_ctl.sh status
```

### Tail API logs
```bash
scripts/dify_ctl.sh logs api
```

## When the deploy script should be preferred
Use the deploy script instead of manual shell steps when:
- the user only wants Dify running locally;
- the machine is macOS and may not have Docker Desktop;
- you want a deterministic, script-first flow that a smaller model can follow;
- you need a reusable path for future machines.

## When manual intervention is still needed
- The user wants Docker Desktop specifically instead of Colima.
- Linux package installation is needed and Docker is not already installed.
- The user wants customized `.env` values beyond basic port overrides.
- The app starts, but model providers / Ollama / reverse proxy / SSL still need app-level setup.
