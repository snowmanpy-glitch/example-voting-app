#!/usr/bin/env bash
# Бекап Postgres у ~/backups, зберігаємо 14 днів
set -euo pipefail
umask 077

main() {
  local dir="$HOME/backups"
  local file="$dir/postgres-$(date +%F_%H%M).dump"
  mkdir -p "$dir"
  cd "$HOME/example-voting-app"

  docker compose exec -T db pg_dump -U postgres -Fc postgres > "$file.tmp"
  mv "$file.tmp" "$file"

  find "$dir" -name 'postgres-*.dump' -mtime +14 -delete
  echo "Backup saved: $file ($(du -h "$file" | cut -f1))"
}

main "$@"