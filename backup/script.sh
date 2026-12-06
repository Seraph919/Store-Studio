#!/bin/sh

set -eu

umask 077

BACKUP_INTERVAL="${BACKUP_INTERVAL:-86400}"
BACKUP_RETENTION="${BACKUP_RETENTION:-14}"
BACKUP_DIR="/backups"

while true; do
    FILE="$BACKUP_DIR/store_$(date -u +%Y-%m-%d_%H-%M-%S).dump"

    echo "Starting database backup..."

    if pg_dump -Fc -f "$FILE.tmp" &&
       pg_restore --list "$FILE.tmp" >/dev/null &&
       mv "$FILE.tmp" "$FILE"; then

        echo "Backup completed: $FILE"

        find "$BACKUP_DIR" -type f \
            -name "store_*.dump" \
            -mtime +"$BACKUP_RETENTION" -delete

        sleep "$BACKUP_INTERVAL"
    else
        rm -f "$FILE.tmp"
        echo "Backup failed. Retrying in 60 seconds." >&2
        sleep 60
    fi
done