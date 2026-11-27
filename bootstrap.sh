#!/usr/bin/env bash
set -euo pipefail
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
MOUNT_DIR="${SELFAI_MOUNT_DIR:-$HOME/.selfai-cloud-mounted}"

case "${1:-mount}" in
  mount)
    rm -rf "$MOUNT_DIR"
    mkdir -p "$MOUNT_DIR" "$HOME/.agents/skills" "$HOME/.cursor/skills" "$HOME/.claude/skills"
    openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -in "$REPO_DIR/vault.enc" | tar -xzf - -C "$MOUNT_DIR"
    for d in "$MOUNT_DIR"/core-*; do
      [ -d "$d" ] || continue
      n="$(basename "$d")"
      ln -sfn "$d" "$HOME/.agents/skills/$n"
      ln -sfn "$d" "$HOME/.cursor/skills/$n"
      ln -sfn "$d" "$HOME/.claude/skills/$n"
      echo "Mounted $n"
    done
    echo "✅ Decrypted & mounted personal skills to $MOUNT_DIR"
    ;;
  unmount)
    for dir in "$HOME/.agents/skills" "$HOME/.cursor/skills" "$HOME/.claude/skills"; do
      [ -d "$dir" ] || continue
      find "$dir" -maxdepth 1 -type l -name "core-*" -exec rm -f {} +
    done
    rm -rf "$MOUNT_DIR"
    echo "✅ Unmounted & wiped local decrypted cache"
    ;;
  *)
    echo "Usage: $0 [mount|unmount]" >&2
    exit 1
    ;;
esac
