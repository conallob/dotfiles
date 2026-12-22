# Cloud sessions

Cloud sessions (claude.ai/code, the Claude mobile app) run on a fresh VM that never sees
`~/.claude` or chezmoi. `setup.sh` gives that VM my skills and preferences from this repo.

## One-time setup

In claude.ai/code, edit the environment and paste this into **Setup script**:

```bash
#!/bin/bash
rm -rf /opt/conallob-dotfiles
git clone --depth 1 https://github.com/conallob/dotfiles /opt/conallob-dotfiles \
  && bash /opt/conallob-dotfiles/cloud/setup.sh
exit 0
```

It registers the clone as a local marketplace and installs the `conall` plugin (skills appear as
`/conall:<skill>`, and the slash commands from `dot_claude/commands/` as `/conall:<command>`), and writes
`~/.claude/CLAUDE.md` from `CLAUDE.md` in this directory. If the plugin install fails it copies
`dot_claude/skills/` and `dot_claude/commands/` into `~/.claude/` instead.

`setup.sh` also includes `gitconfig.claude-ai` from `~/.gitconfig` (`include.path`) and sources
`claude-code-env.sh` (repo root) from `~/.bashrc`. That script loads `shell.d/env.claude-ai`, then
`shell.d/env.claude-ai.<login username>` if present, and appends them to `CLAUDE_ENV_FILE` when set.
It can also be fetched and evaluated on its own as a session startup script, falling back to the
clone in `/opt/conallob-dotfiles` (override with `CLAUDE_DOTFILES_DIR`).
The `conall` plugin's SessionStart hook (`plugins/conall/hooks/claude-code-env.sh`) runs it in the
session, where `CLAUDE_ENV_FILE` is set, so the variables also reach the commands Claude runs, which
skip `~/.bashrc`. `dot_config/git/config.tmpl` pulls in the same `gitconfig.claude-ai`
with chezmoi's `include`, so those git settings are defined once. Keep both files free of
templating: the VM has no chezmoi.

For the work account, signing with a GPG key (UID `conall@andromeda.ai`) needs the environment
variable `CLAUDE_AI_GPG_KEY`: the base64 of `gpg --armor --export-secret-keys <key id>`, from a key
with no passphrase. The setup script cannot read the environment's variables and the tool's shell
does not source `~/.bashrc`, so the `conall` plugin's SessionStart hook
(`plugins/conall/hooks/signing-key.sh`) imports the key and sets `gpg.format` and `user.signingkey`
in the global git config when `CLAUDE_CODE_USER_EMAIL` is exactly `conall@andromeda.ai`. Without the variable
the harness's signing stays in place. If the keyring holds several secret keys, the last primary key
listed wins. Use a primary-only key: the lookup reads primary fingerprints only, so avoid subkeys,
which would leave gpg to choose the signing key.

To capture Claude Code sessions with [Atuin Threads](https://docs.atuin.sh/latest/ai/threads/) and sync
them end to end encrypted, save `ATUIN_USERNAME`, `ATUIN_PASSWORD` and `ATUIN_ENCRYPTION_KEY` as secrets
on the environment, allow `api.atuin.sh` and `hub.atuin.sh` in its network policy, and have the setup script
install `atuin` with `cloud/install-atuin.sh`, a checksum-verified download of the latest release:

```bash
curl -fsSL https://raw.githubusercontent.com/conallob/dotfiles/main/cloud/install-atuin.sh | bash || echo "atuin install failed; continuing" >&2
```

The `conall` plugin's SessionStart hook (`plugins/conall/hooks/atuin-threads.sh`) then runs
`atuin login` (a no-op once signed in) and `atuin threads setup claude-code --yes`. It skips quietly
when `atuin` or any of the three is missing. Atuin has no token login, so an Atuin API token isn't used.

**Known limitation: 2FA.** If the Atuin account has two-factor authentication enabled, the hook's
`atuin login` fails with `A two-factor code is required` and thread capture stays off for the session.
A TOTP code expires in about 30 seconds, so it can't be saved as a secret, and Atuin offers no
unattended credential for 2FA accounts. This is requested upstream in
[atuinsh/atuin#5042](https://github.com/atuinsh/atuin/issues/5042) and tracked here in
[conallob/dotfiles#127](https://github.com/conallob/dotfiles/issues/127). Until then, use an account
without 2FA for this hook.

The clone is deliberately shallow and submodule-free. Adding `conallob/dotfiles` from GitHub as a
marketplace would also clone the private `dot_ssh` submodule, which a cloud VM can't read.

## Checking it worked

In a new cloud session, `/context` should list `/root/.claude/CLAUDE.md` under **Memory files**,
and the skills list should show the `conall:` skills.

## Updates

Anthropic caches the environment after setup for about a week, and reruns the script when the
cache expires or the script is edited. A change here reaches cloud sessions at the next rerun;
edit the pasted script (e.g. add a comment) to force one.

`CLAUDE.md` here is a hand-kept copy of the portable parts of `dot_claude/CLAUDE.md.tmpl`.
