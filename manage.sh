#!/usr/bin/env bash
# ClinicHIS Docker manager for Linux, macOS and WSL.
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
cd "$SCRIPT_DIR"
info(){ printf '[INFO] %s\n' "$*"; }
ok(){ printf '[OK] %s\n' "$*"; }
fail(){ printf '[ERROR] %s\n' "$*" >&2; exit 1; }
command -v docker >/dev/null 2>&1 || fail "Docker is not installed or not in PATH."
docker compose version >/dev/null 2>&1 || fail "Docker Compose v2 is required."
[ -f docker-compose.yml ] || fail "docker-compose.yml not found."
usage(){
cat <<'EOF'
ClinicHIS Docker manager
Usage: ./manage.sh [command] [argument]
  menu                 Interactive menu (default)
  build                Build frontend, backend and gateway images
  start                Start the stack
  build-start          Build and start the stack
  rebuild              Rebuild and recreate the stack
  stop                 Stop containers; preserve data
  restart              Restart containers
  logs [-f] [service]  Show the last 100 log lines
  status               Show container status
  shell <service>      Shell: db, backend, frontend or gateway
  start-ssl            Start with docker-compose.ssl.yml
  stop-ssl             Stop SSL stack
  clean                Remove containers/network; preserve named volumes
  help                 Show this help

The default docker-compose.override.yml is loaded automatically.
Development mode is unavailable. Push/tag and destructive cleanup are omitted.
EOF
}
compose(){ docker compose "$@"; }
ssl_compose(){ docker compose -f docker-compose.yml -f docker-compose.override.yml -f docker-compose.ssl.yml "$@"; }
build_stack(){ info "Building images..."; compose build; ok "Build completed."; }
start_stack(){ compose up -d; ok "ClinicHIS started."; }
build_start(){ compose up -d --build; ok "ClinicHIS built and started."; }
rebuild_stack(){ compose up -d --build --force-recreate; ok "ClinicHIS rebuilt and recreated."; }
stop_stack(){ compose stop; ok "Containers stopped; volumes preserved."; }
restart_stack(){ compose restart; ok "Containers restarted."; }
show_logs(){
  FOLLOW=()
  SERVICE=()
  while [ "$#" -gt 0 ]; do
    case "$1" in -f|--follow) FOLLOW=(-f) ;; *) SERVICE+=("$1") ;; esac
    shift
  done
  compose logs --tail=100 "${FOLLOW[@]}" "${SERVICE[@]}"
}
open_shell(){
  SERVICE="$1"
  case "$SERVICE" in db|backend|frontend|gateway) ;; *) fail "Usage: manage.sh shell <db|backend|frontend|gateway>" ;; esac
  compose exec "$SERVICE" sh
}
start_ssl(){
  [ -f docker-compose.ssl.yml ] || fail "docker-compose.ssl.yml is missing."
  ssl_compose up -d --build
  ok "SSL stack started."
}
stop_ssl(){
  [ -f docker-compose.ssl.yml ] || fail "docker-compose.ssl.yml is missing."
  ssl_compose stop
  ok "SSL stack stopped; volumes preserved."
}
clean_stack(){
  printf '[WARNING] This removes containers and networks but preserves named data volumes.\n'
  read -r -p "Continue? [y/N] " answer
  case "$answer" in y|Y) compose down; ok "Containers removed; data volumes preserved." ;; *) info "Cancelled." ;; esac
}
menu(){
  while true; do
    printf '\nClinicHIS - Docker Management\n'
    printf '%s\n' '1) Build images' '2) Start containers' '3) Build and start' '4) Rebuild and recreate' '5) Stop containers' '6) Restart containers' '7) Status' '8) View logs' '9) Follow logs' '10) Shell access' '11) Start with SSL' '12) Stop SSL' '13) Clean containers (preserve data)' '0) Exit'
    read -r -p "Select: " choice
    case "$choice" in
      1) build_stack ;; 2) start_stack ;; 3) build_start ;; 4) rebuild_stack ;;
      5) stop_stack ;; 6) restart_stack ;; 7) compose ps ;; 8) show_logs ;;
      9) show_logs -f ;; 10) read -r -p "Service: " svc; open_shell "$svc" ;;
      11) start_ssl ;; 12) stop_ssl ;; 13) clean_stack ;; 0) exit 0 ;;
      *) info "Invalid selection." ;;
    esac
  done
}
CMD=menu
if [ "$#" -gt 0 ]; then CMD="$1"; fi
case "$CMD" in
  menu|-i|--interactive) menu ;;
  build) build_stack ;;
  start) start_stack ;;
  build-start) build_start ;;
  rebuild) rebuild_stack ;;
  stop) stop_stack ;;
  restart) restart_stack ;;
  logs) shift || true; show_logs "$@" ;;
  status) compose ps ;;
  shell) shift || true; [ "$#" -eq 1 ] || fail "Usage: manage.sh shell <service>"; open_shell "$1" ;;
  start-ssl) start_ssl ;;
  stop-ssl) stop_ssl ;;
  clean) clean_stack ;;
  help|-h|--help) usage ;;
  dev|dev-logs|stop-dev) fail "Development mode is unavailable: docker-compose.dev.yml is missing." ;;
  push|tag) fail "Push/tag is omitted because Compose uses upstream OpenMRS image names." ;;
  clean-volumes|clean-all) fail "Destructive volume/image cleanup is intentionally not provided." ;;
  *) usage; fail "Unknown command: $CMD" ;;
esac
