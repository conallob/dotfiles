#!/bin/bash
#
# install-atuin.sh - install the latest stable atuin release on a Claude Code cloud VM.
#
# Run from the environment's setup script, which has no chezmoi and no clone to rely on:
#   curl -fsSL https://raw.githubusercontent.com/conallob/dotfiles/main/cloud/install-atuin.sh | bash
# It downloads the static (musl) build from GitHub releases and checks its published SHA-256
# before installing. Does nothing if atuin is already on PATH, or on an unsupported architecture.
# Exits non-zero on any failure, so the caller decides whether that blocks anything.
#
# Env vars:
#   ATUIN_INSTALL_DIR - where to put the binary (default: /usr/local/bin)

set -euo pipefail

command -v atuin >/dev/null 2>&1 && exit 0

case "$(uname -m)" in
  x86_64 | aarch64) ;;
  *) echo "install-atuin: no release build for $(uname -m); skipping" >&2; exit 0 ;;
esac

target="$(uname -m)-unknown-linux-musl"
base=https://github.com/atuinsh/atuin/releases/latest/download

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"

curl -fsSL -o atuin.tar.gz "$base/atuin-$target.tar.gz"
curl -fsSL -o atuin.sha256 "$base/atuin-$target.tar.gz.sha256"
echo "$(cut -d' ' -f1 atuin.sha256)  atuin.tar.gz" | sha256sum -c -
tar -xzf atuin.tar.gz
install -m 0755 "atuin-$target/atuin" "${ATUIN_INSTALL_DIR:-/usr/local/bin}/atuin"
echo "install-atuin: installed $("${ATUIN_INSTALL_DIR:-/usr/local/bin}/atuin" --version)" >&2
