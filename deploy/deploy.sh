#!/usr/bin/env bash
# Деплой на home-serv: deploy.sh <commit SHA>
set -euo pipefail

main() {
  local tag="${1:-${SSH_ORIGINAL_COMMAND:-}}"
  if [[ ! "$tag" =~ ^[0-9a-f]{40}$ ]]; then
    echo "Usage: deploy.sh <40-char commit SHA>" >&2
    exit 1
  fi

  cd "$HOME/example-voting-app"
  git fetch --quiet origin
  git checkout --quiet --detach "$tag"

  export IMAGE_TAG="$tag"
  docker compose pull --quiet
  docker compose up -d --no-build --wait --remove-orphans

  echo "$(date -Is) $tag" >> "$HOME/deploy-history.log"
  docker image prune -f
}

main "$@"