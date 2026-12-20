#!/bin/bash
# Cron entry point: load the weather, then dump the database to the archive.
set -o pipefail

export XDG_RUNTIME_DIR="/run/user/$(id -u)"   # rootless podman under cron
DIR="$(cd "$(dirname "$0")" && pwd)"
ARCHIVE=/mnt/backup/projects/weather_archive
KEEP=2   # number of dumps to keep in the archive

"$DIR/weather" || exit 1

dump="$ARCHIVE/weather_$(date +"%Y-%m-%d-%H").sql"
if podman exec psql_weather pg_dump -U postgres weather > "$dump.tmp"; then
    mv "$dump.tmp" "$dump"
    ls -1t "$ARCHIVE"/weather_*.sql | tail -n +$((KEEP + 1)) | xargs -r rm --
else
    rm -f "$dump.tmp"
    echo "pg_dump failed" >&2
    exit 1
fi
