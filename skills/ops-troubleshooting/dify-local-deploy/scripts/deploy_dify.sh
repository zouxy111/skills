#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

DIFY_DIR="${DIFY_DIR:-$HOME/dify}"
DIFY_REPO="${DIFY_REPO:-https://github.com/langgenius/dify.git}"
DIFY_TAG="${DIFY_TAG:-latest}"
WAIT_SECONDS="${WAIT_SECONDS:-240}"
FORCE_CHECKOUT="${FORCE_CHECKOUT:-0}"
HOST_HTTP_PORT_OVERRIDE="${EXPOSE_NGINX_PORT:-}"
HOST_HTTPS_PORT_OVERRIDE="${EXPOSE_NGINX_SSL_PORT:-}"

resolve_tag() {
  if [[ "$DIFY_TAG" != "latest" ]]; then
    printf '%s\n' "$DIFY_TAG"
    return 0
  fi

  local latest
  latest=$(
    curl -fsSL https://api.github.com/repos/langgenius/dify/releases/latest 2>/dev/null \
      | tr -d '\n' \
      | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p'
  )
  if [[ -n "$latest" && "$latest" != "null" ]]; then
    printf '%s\n' "$latest"
  else
    printf 'main\n'
  fi
}

prepare_repo() {
  local target_tag="$1"

  if [[ -e "$DIFY_DIR" && ! -d "$DIFY_DIR" ]]; then
    die "DIFY_DIR exists but is not a directory: $DIFY_DIR"
  fi

  if [[ ! -d "$DIFY_DIR/.git" ]]; then
    if [[ -d "$DIFY_DIR" ]] && [[ -n "$(find "$DIFY_DIR" -mindepth 1 -maxdepth 1 2>/dev/null | head -n 1)" ]]; then
      die "DIFY_DIR already exists and is not an empty git repo: $DIFY_DIR"
    fi
    log "Cloning Dify ($target_tag) into $DIFY_DIR"
    git clone --branch "$target_tag" "$DIFY_REPO" "$DIFY_DIR"
    return 0
  fi

  if [[ "$FORCE_CHECKOUT" != "1" ]] && [[ -n "$(git -C "$DIFY_DIR" status --porcelain 2>/dev/null || true)" ]]; then
    die "Existing Dify repo has local changes. Commit/stash them first, choose another DIFY_DIR, or rerun with FORCE_CHECKOUT=1."
  fi

  log "Updating existing Dify repo in $DIFY_DIR"
  git -C "$DIFY_DIR" fetch --tags --force origin
  git -C "$DIFY_DIR" checkout -f "$target_tag"
}

prepare_env() {
  local env_file="$DIFY_DIR/docker/.env"
  local example_file="$DIFY_DIR/docker/.env.example"

  [[ -f "$example_file" ]] || die "Missing .env.example under $DIFY_DIR/docker"

  if [[ ! -f "$env_file" ]]; then
    cp "$example_file" "$env_file"
    log "Created $env_file"
  else
    log "Keeping existing $env_file"
  fi

  if [[ -n "$HOST_HTTP_PORT_OVERRIDE" ]]; then
    set_env_key "$env_file" EXPOSE_NGINX_PORT "$HOST_HTTP_PORT_OVERRIDE"
    log "Set EXPOSE_NGINX_PORT=$HOST_HTTP_PORT_OVERRIDE"
  fi
  if [[ -n "$HOST_HTTPS_PORT_OVERRIDE" ]]; then
    set_env_key "$env_file" EXPOSE_NGINX_SSL_PORT "$HOST_HTTPS_PORT_OVERRIDE"
    log "Set EXPOSE_NGINX_SSL_PORT=$HOST_HTTPS_PORT_OVERRIDE"
  fi
}

compose_up() {
  log "Starting Dify via docker compose"
  (
    cd "$DIFY_DIR/docker"
    docker compose up -d
  ) || die "docker compose up failed. If port 80/443 is occupied, rerun with EXPOSE_NGINX_PORT=8080 EXPOSE_NGINX_SSL_PORT=8443."
}

main() {
  ensure_docker_runtime

  local target_tag
  target_tag=$(resolve_tag)
  log "Using Dify ref: $target_tag"

  prepare_repo "$target_tag"
  prepare_env
  compose_up

  local env_file="$DIFY_DIR/docker/.env"
  local host_port
  host_port=$(read_env_key "$env_file" EXPOSE_NGINX_PORT 80)
  local base_url="http://localhost:${host_port}"

  log "Waiting for $base_url/install"
  if ! wait_for_http "$base_url/install" "$WAIT_SECONDS"; then
    warn "HTTP check did not succeed within ${WAIT_SECONDS}s. Containers may still be starting."
  fi

  log "Dify deploy complete"
  printf '\nDify directory: %s\n' "$DIFY_DIR"
  printf 'Init URL: %s/install\n' "$base_url"
  printf 'App URL:  %s\n\n' "$base_url"
  (
    cd "$DIFY_DIR/docker"
    docker compose ps
  )
}

main "$@"
