# SessionStart hook: sign this cloud VM in to Atuin and turn on Atuin Threads capture for
# Claude Code, so the session syncs end to end encrypted with my other machines.
#
# Runs here, not in the environment setup script, because only a session can read the
# environment's saved secrets. Needs atuin 18.30.0 or later on PATH (installed by the setup
# script) and these secrets saved on the environment:
#   ATUIN_API_TOKEN       from https://hub.atuin.sh/settings/access-tokens
#   ATUIN_ENCRYPTION_KEY  printed by `atuin key`
# Atuin reads both itself, so neither reaches a command line or this script's output. A token
# works with 2FA enabled, which a username and password can't do unattended.
# The environment's network must also allow Atuin's sync hosts.
#
# Always exits 0 so it never blocks a session. `atuin login` is a no-op once signed in.
# Failures log the first line of atuin's output, which holds the reason (the last line is a source
# location).
[ "${CLAUDE_CODE_REMOTE:-}" = true ] || exit 0

if ! command -v atuin >/dev/null 2>&1; then
  echo "atuin-threads hook: atuin is not installed; skipping" >&2
  exit 0
fi
if [ -z "${ATUIN_API_TOKEN:-}" ] || [ -z "${ATUIN_ENCRYPTION_KEY:-}" ]; then
  echo "atuin-threads hook: ATUIN_API_TOKEN or ATUIN_ENCRYPTION_KEY not set; skipping" >&2
  exit 0
fi
# Without token support, a bare `atuin login` would wait on a browser sign-in.
if ! atuin login --help 2>/dev/null | grep -q -- '--token'; then
  echo "atuin-threads hook: atuin is older than 18.30.0, which added token login; skipping" >&2
  exit 0
fi

# Capture is only useful if it can sync, since the VM is discarded, so sign in first.
if ! out=$(timeout 60 atuin login </dev/null 2>&1); then
  echo "atuin-threads hook: atuin login failed: $(printf '%s' "$out" | head -n 1)" >&2
  exit 0
fi
if ! out=$(timeout 60 atuin threads setup claude-code --yes </dev/null 2>&1); then
  echo "atuin-threads hook: atuin threads setup failed: $(printf '%s' "$out" | head -n 1)" >&2
  exit 0
fi
echo "atuin-threads hook: signed in and capturing Claude Code threads" >&2
exit 0
