#!/usr/bin/env bash
set -euo pipefail

export DOCKER_HOST=unix:///var/run/docker.sock
export DOCKER_BUILDKIT=0

REPO_URL="${1:?Usage: $0 <github-repo-url> <dockerhub-image>}"
IMAGE_NAME="${2:?Usage: $0 <github-repo-url> <dockerhub-image>}"

WORKDIR="/tmp/repo-build"
rm -rf "$WORKDIR"
git clone --depth 1 "$REPO_URL" "$WORKDIR"
rm -rf "$WORKDIR/.git"

if [[ -n "${DOCKER_USER:-}" && -n "${DOCKER_PASS:-}" ]]; then
  echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin
fi

docker build -t "$IMAGE_NAME" "$WORKDIR"

if [[ -n "${DOCKER_USER:-}" && -n "${DOCKER_PASS:-}" ]]; then
  docker push "$IMAGE_NAME"
fi
