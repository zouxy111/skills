#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

DIFY_DIR="${DIFY_DIR:-$HOME/dify}"
COMPOSE_DIR="$DIFY_DIR/docker"
ACTION="${1:-status}"
shift || true

ensure_compose_dir() {
  [[ -d "$COMPOSE_DIR" ]] || die "Missing Dify compose directory: $COMPOSE_DIR"
}

maybe_start_colima() {
  if docker info >/dev/null 2>&1; then
    return 0
  fi
  if is_macos && have_cmd colima; then
    start_colima
    return 0
  fi
  die "Docker daemon is unreachable. Start Docker or Colima first."
}

print_urls() {
  local env_file="$COMPOSE_DIR/.env"
  local host_port
  host_port=$(read_env_key "$env_file" EXPOSE_NGINX_PORT 80)
  printf 'Init URL: http://localhost:%s/install\n' "$host_port"
  printf 'App URL:  http://localhost:%s\n' "$host_port"
}

case "$ACTION" in
  status)
    ensure_compose_dir
    maybe_start_colima
    (cd "$COMPOSE_DIR" && docker compose ps)
    print_urls
    ;;
  start)
    ensure_compose_dir
    maybe_start_colima
    (cd "$COMPOSE_DIR" && docker compose up -d)
    print_urls
    ;;
  stop)
    ensure_compose_dir
    maybe_start_colima
    (cd "$COMPOSE_DIR" && docker compose down)
    ;;
  restart)
    ensure_compose_dir
    maybe_start_colima
    (cd "$COMPOSE_DIR" && docker compose down && docker compose up -d)
    print_urls
    ;;
  logs)
    ensure_compose_dir
    maybe_start_colima
    (cd "$COMPOSE_DIR" && docker compose logs --tail=200 "$@")
    ;;
  ps)
    ensure_compose_dir
    maybe_start_colima
    (cd "$COMPOSE_DIR" && docker compose ps)
    ;;
  urls|url)
    ensure_compose_dir
    print_urls
    ;;
  *)
    cat <<USAGE >&2
Usage: $(basename "$0") [status|start|stop|restart|logs|ps|urls] [service]

Examples:
  $(basename "$0") status
  $(basename "$0") logs api
  DIFY_DIR=/opt/dify $(basename "$0") restart
USAGE
    exit 2
    ;;
esac
