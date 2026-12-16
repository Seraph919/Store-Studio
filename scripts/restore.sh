#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

AUTO_YES=0
NO_PREBACKUP=0
USE_LATEST=0
LIST_ONLY=0
TARGET=""

usage() {
    cat <<'EOF'
Usage: scripts/restore.sh [OPTIONS] [<backup-name-or-local-file> | --latest]

Safely restore the PostgreSQL database from a backup:
  1. Verifies the backup dump
  2. Stops gateway and backend to close active database connections
  3. Takes a pre-restore safety snapshot and restores into postgres
  4. Flushes Redis cache and restarts backend and gateway

Options:
  -l, --list           List backups stored in the backup volume
      --latest         Restore the latest store_*.dump from the backup volume
  -y, --yes            Skip confirmation prompt
      --no-prebackup   Skip creating a pre-restore safety snapshot
  -h, --help           Show this help message
EOF
}

while [[ "$#" -gt 0 ]]; do
    case "$1" in
        -l|--list)
            LIST_ONLY=1
            shift
            ;;
        --latest)
            USE_LATEST=1
            shift
            ;;
        -y|--yes)
            AUTO_YES=1
            shift
            ;;
        --no-prebackup)
            NO_PREBACKUP=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
        *)
            if [[ -n "$TARGET" ]]; then
                echo "Unexpected extra argument: $1" >&2
                usage >&2
                exit 2
            fi
            TARGET="$1"
            shift
            ;;
    esac
done

# Ensure postgres and backup containers are running so /backups and pg_restore are available.
docker compose up -d --wait postgres backup >/dev/null

if [[ "$LIST_ONLY" -eq 1 ]]; then
    docker compose exec -T backup /script/restore.sh --list
    exit 0
fi

if [[ "$USE_LATEST" -eq 1 && -n "$TARGET" ]]; then
    echo "Cannot specify both --latest and a target file." >&2
    exit 2
fi

if [[ "$USE_LATEST" -eq 0 && -z "$TARGET" ]]; then
    docker compose exec -T backup /script/restore.sh --list
    echo ""
    usage >&2
    exit 2
fi

LOCAL_FILE=""
DISPLAY_TARGET="$TARGET"
if [[ "$USE_LATEST" -eq 1 ]]; then
    DISPLAY_TARGET="latest backup in /backups"
elif [[ -f "$TARGET" ]]; then
    LOCAL_FILE="$TARGET"
    DISPLAY_TARGET="local file '$TARGET'"
fi

if [[ "$AUTO_YES" -ne 1 ]]; then
    if [[ ! -t 0 ]]; then
        echo "Refusing destructive restore non-interactively without --yes." >&2
        exit 1
    fi
    read -r -p "This will stop gateway/backend and overwrite the database from $DISPLAY_TARGET. Type 'yes' to continue: " REPLY
    if [[ "$REPLY" != "yes" ]]; then
        echo "Restore cancelled."
        exit 1
    fi
fi

WAS_GATEWAY_RUNNING=0
WAS_BACKEND_RUNNING=0
if [[ -n "$(docker compose ps -q --status running gateway)" ]]; then
    WAS_GATEWAY_RUNNING=1
fi
if [[ -n "$(docker compose ps -q --status running backend)" ]]; then
    WAS_BACKEND_RUNNING=1
fi

restart_services() {
    if [[ "$WAS_BACKEND_RUNNING" -eq 1 ]]; then
        echo "Starting backend..."
        docker compose up -d --wait backend
    fi
    if [[ "$WAS_GATEWAY_RUNNING" -eq 1 ]]; then
        echo "Starting gateway..."
        docker compose up -d gateway
    fi
}
trap restart_services EXIT

if [[ "$WAS_GATEWAY_RUNNING" -eq 1 || "$WAS_BACKEND_RUNNING" -eq 1 ]]; then
    echo "Stopping gateway and backend to release database connections..."
    docker compose stop gateway backend
fi

RESTORE_ARGS=(--yes)
if [[ "$NO_PREBACKUP" -eq 1 ]]; then
    RESTORE_ARGS+=(--no-prebackup)
fi

if [[ -n "$LOCAL_FILE" ]]; then
    RESTORE_ARGS+=(-)
    docker compose exec -T backup /script/restore.sh "${RESTORE_ARGS[@]}" < "$LOCAL_FILE"
elif [[ "$USE_LATEST" -eq 1 ]]; then
    RESTORE_ARGS+=(--latest)
    docker compose exec -T backup /script/restore.sh "${RESTORE_ARGS[@]}"
else
    RESTORE_ARGS+=("$TARGET")
    docker compose exec -T backup /script/restore.sh "${RESTORE_ARGS[@]}"
fi

if [[ -n "$(docker compose ps -q --status running redis)" ]]; then
    echo "Flushing Redis cache..."
    docker compose exec -T redis redis-cli FLUSHALL >/dev/null
fi

restart_services
trap - EXIT

echo "Database restore complete."
