#!/usr/bin/env bash
set -Eeuo pipefail

have_cmd() {
  command -v "$1" >/dev/null 2>&1
}

log() {
  printf '[dify-skill] %s\n' "$*"
}

warn() {
  printf '[dify-skill][warn] %s\n' "$*" >&2
}

die() {
  printf '[dify-skill][error] %s\n' "$*" >&2
  exit 1
}

os_name() {
  uname -s
}

is_macos() {
  [[ "$(os_name)" == "Darwin" ]]
}

brew_install_formulae() {
  local missing=()
  for formula in "$@"; do
    if ! brew list --formula "$formula" >/dev/null 2>&1; then
      missing+=("$formula")
    fi
  done
  if [[ ${#missing[@]} -gt 0 ]]; then
    log "Installing via Homebrew: ${missing[*]}"
    brew install "${missing[@]}"
  fi
}

ensure_brew() {
  have_cmd brew || die "Homebrew is required on macOS when Docker/Colima is missing. Install Homebrew first: https://brew.sh"
}

ensure_docker_compose_plugin_dir() {
  local plugin_dir="/opt/homebrew/lib/docker/cli-plugins"
  [[ -d "$plugin_dir" ]] || return 0
  if docker compose version >/dev/null 2>&1; then
    return 0
  fi

  ensure_brew
  brew_install_formulae jq
  mkdir -p "$HOME/.docker"
  local config_file="$HOME/.docker/config.json"
  if [[ ! -f "$config_file" ]]; then
    printf '{}\n' > "$config_file"
  fi

  local tmp
  tmp=$(mktemp)
  jq --arg plugin_dir "$plugin_dir" '
    . + {cliPluginsExtraDirs: ((.cliPluginsExtraDirs // []) + [$plugin_dir] | unique)}
  ' "$config_file" > "$tmp"
  mv "$tmp" "$config_file"
}

colima_is_running() {
  have_cmd colima && colima status 2>/dev/null | grep -q 'is running'
}

start_colima() {
  local cpu="${COLIMA_CPU:-4}"
  local memory="${COLIMA_MEMORY:-8}"
  local disk="${COLIMA_DISK:-60}"
  local vm_type="${COLIMA_VM_TYPE:-vz}"

  ensure_brew
  brew_install_formulae colima docker docker-compose jq git
  ensure_docker_compose_plugin_dir

  if ! colima_is_running; then
    log "Starting Colima (cpu=${cpu}, memory=${memory}GiB, disk=${disk}GiB, vm=${vm_type})"
    local args=(start --cpu "$cpu" --memory "$memory" --disk "$disk")
    if [[ -n "$vm_type" ]]; then
      args+=(--vm-type "$vm_type")
    fi
    colima "${args[@]}"
  fi

  docker info >/dev/null 2>&1 || die "Docker daemon is still unreachable after starting Colima."
}

ensure_docker_runtime() {
  local use_colima="${USE_COLIMA:-auto}"
  local auto_install="${AUTO_INSTALL:-1}"

  if have_cmd docker && docker compose version >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    return 0
  fi

  if is_macos; then
    ensure_brew

    if [[ "$auto_install" == "1" ]]; then
      local formulae=(git jq)
      have_cmd docker || formulae+=(docker)
      have_cmd colima || formulae+=(colima)
      if ! docker compose version >/dev/null 2>&1; then
        formulae+=(docker-compose)
      fi
      brew_install_formulae "${formulae[@]}"
      ensure_docker_compose_plugin_dir
    fi

    if have_cmd docker && docker compose version >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
      return 0
    fi

    if [[ "$use_colima" == "never" ]]; then
      die "Docker daemon is unavailable and USE_COLIMA=never. Start Docker Desktop or allow Colima."
    fi

    start_colima
    return 0
  fi

  have_cmd docker || die "docker command not found. Install Docker Engine first."
  docker compose version >/dev/null 2>&1 || die "docker compose is unavailable. Install Docker Compose v2 first."
  docker info >/dev/null 2>&1 || die "Docker daemon is unreachable. Start Docker first."
}

set_env_key() {
  local file="$1"
  local key="$2"
  local value="$3"
  if grep -qE "^${key}=" "$file"; then
    sed -i.bak "s|^${key}=.*|${key}=${value}|" "$file"
    rm -f "$file.bak"
  else
    printf '%s=%s\n' "$key" "$value" >> "$file"
  fi
}

read_env_key() {
  local file="$1"
  local key="$2"
  local default_value="${3:-}"
  if [[ -f "$file" ]] && grep -qE "^${key}=" "$file"; then
    grep -E "^${key}=" "$file" | tail -n 1 | cut -d'=' -f2-
  else
    printf '%s' "$default_value"
  fi
}

wait_for_http() {
  local url="$1"
  local seconds="${2:-240}"
  local i
  for ((i = 1; i <= seconds; i++)); do
    if curl -fsS -o /dev/null --max-time 5 "$url"; then
      return 0
    fi
    sleep 1
  done
  return 1
}
