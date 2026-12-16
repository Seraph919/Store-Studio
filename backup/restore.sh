#!/bin/sh

set -eu

umask 077

BACKUP_DIR="${BACKUP_DIR:-/backups}"
AUTO_YES=0
PREBACKUP=1
USE_LATEST=0
LIST_ONLY=0
TARGET=""
TEMP_DUMP=""

cleanup() {
    if [ -n "$TEMP_DUMP" ] && [ -f "$TEMP_DUMP" ]; then
        rm -f "$TEMP_DUMP"
    fi
}
trap cleanup EXIT INT TERM

usage() {
    cat <<'EOF'
Usage: restore.sh [OPTIONS] [<dump-file-or-name> | --latest | -]

Restore PostgreSQL database from a custom-format (.dump) backup.

Options:
  -l, --list           List available backup files and exit
      --latest         Restore the most recent store_*.dump in /backups
  -y, --yes            Skip interactive confirmation prompt
      --no-prebackup   Skip creating a pre-restore safety snapshot
  -h, --help           Show this help message
EOF
}

list_backups() {
    echo "Available backups in $BACKUP_DIR:"
    found=0
    for f in "$BACKUP_DIR"/*.dump; do
        if [ -f "$f" ]; then
            ls -lh "$f"
            found=1
        fi
    done
    if [ "$found" -eq 0 ]; then
        echo "  (none found)"
    fi
}

while [ "$#" -gt 0 ]; do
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
            PREBACKUP=0
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -)
            TARGET="-"
            shift
            ;;
        -*)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
        *)
            if [ -n "$TARGET" ]; then
                echo "Unexpected extra argument: $1" >&2
                usage >&2
                exit 2
            fi
            TARGET="$1"
            shift
            ;;
    esac
done

if [ "$LIST_ONLY" -eq 1 ]; then
    list_backups
    exit 0
fi

if [ "$USE_LATEST" -eq 1 ] && [ -n "$TARGET" ]; then
    echo "Cannot specify both --latest and an explicit target." >&2
    exit 2
fi

if [ "$USE_LATEST" -eq 1 ]; then
    TARGET=""
    for f in "$BACKUP_DIR"/store_*.dump; do
        if [ -f "$f" ]; then
            TARGET="$f"
        fi
    done
    if [ -z "$TARGET" ]; then
        echo "No store_*.dump backups found in $BACKUP_DIR." >&2
        exit 1
    fi
elif [ -z "$TARGET" ]; then
    list_backups
    echo ""
    echo "Specify a backup file, --latest, or '-' for stdin." >&2
    exit 2
elif [ "$TARGET" = "-" ]; then
    TEMP_DUMP="/tmp/restore_$$.dump"
    cat > "$TEMP_DUMP"
    TARGET="$TEMP_DUMP"
elif [ "${TARGET#/}" = "$TARGET" ]; then
    TARGET="$BACKUP_DIR/$TARGET"
fi

if [ ! -f "$TARGET" ] || [ ! -s "$TARGET" ]; then
    echo "Backup file not found or empty: $TARGET" >&2
    exit 1
fi

echo "Verifying backup archive: $TARGET"
if ! pg_restore --list "$TARGET" >/dev/null; then
    echo "Invalid or corrupted backup archive: $TARGET" >&2
    exit 1
fi

echo "Checking PostgreSQL readiness (${PGHOST:-localhost}:${PGPORT:-5432}/${PGDATABASE:-})..."
if ! pg_isready -q; then
    echo "PostgreSQL is not ready." >&2
    exit 1
fi

if [ "$AUTO_YES" -ne 1 ]; then
    if [ ! -t 0 ]; then
        echo "Refusing destructive restore non-interactively without --yes." >&2
        exit 1
    fi
    printf "This will overwrite database '%s' from '%s'. Type 'yes' to continue: " "${PGDATABASE:-postgres}" "$TARGET"
    read -r REPLY
    if [ "$REPLY" != "yes" ]; then
        echo "Restore cancelled."
        exit 1
    fi
fi

if [ "$PREBACKUP" -eq 1 ]; then
    SAFETY_FILE="$BACKUP_DIR/pre_restore_$(date -u +%Y-%m-%d_%H-%M-%S).dump"
    echo "Creating pre-restore safety snapshot: $SAFETY_FILE"
    if pg_dump -Fc -f "${SAFETY_FILE}.tmp" &&
       pg_restore --list "${SAFETY_FILE}.tmp" >/dev/null &&
       mv "${SAFETY_FILE}.tmp" "$SAFETY_FILE"; then
        echo "Safety snapshot saved: $SAFETY_FILE"
    else
        rm -f "${SAFETY_FILE}.tmp"
        echo "Failed to create pre-restore safety snapshot; aborting restore." >&2
        exit 1
    fi
fi

echo "Restoring database '${PGDATABASE:-postgres}' from '$TARGET'..."
pg_restore \
    --clean \
    --if-exists \
    --no-owner \
    --no-privileges \
    --single-transaction \
    --exit-on-error \
    -d "$PGDATABASE" \
    "$TARGET"

echo "Restore completed successfully."
