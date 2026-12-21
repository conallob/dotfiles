#!/usr/bin/env bash
# Push the rendered ~/.ssh/authorized_keys to every host in your ssh config.
#
# authorized_keys is rendered by chezmoi from 1Password
# (dot_ssh/private_authorized_keys.tmpl), which remote hosts can't do. Run
# this from a machine that can, to distribute the result.
#
# Hosts come from the non-wildcard "Host" entries in ~/.ssh/config and
# ~/.ssh/config.d/*, or from the arguments. Default is a dry run: it connects
# read-only and reports which hosts differ. Nothing is written without --apply.
#
# Usage: ssh-distribute-keys.sh [--apply] [--force] [-x HOST]... [HOST...]

set -euo pipefail

# Entries that are in the ssh config but are not shell hosts (the iocoop
# serial-console service for metis).
excluded=(metis-oob)
apply=0
force=0
hosts=()

usage() { sed -n '2,/^$/s/^# \{0,1\}//p' "$0"; }

while (($#)); do
  case $1 in
    --apply) apply=1 ;;
    --force) force=1 ;;
    -x) shift; excluded+=("${1:?-x needs a host}") ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
    *) hosts+=("$1") ;;
  esac
  shift
done

keys=$(mktemp)
remote=$(mktemp)
trap 'rm -f "$keys" "$remote"' EXIT

chezmoi cat ~/.ssh/authorized_keys >"$keys"

# Refuse an empty or implausible file: pushing it would lock everyone out.
nkeys=$(grep -cE '^(ssh-|ecdsa-|sk-)' "$keys" || true)
if ((nkeys == 0)); then
  echo "rendered authorized_keys has no keys; is 1Password reachable?" >&2
  exit 1
fi

# Refuse a file that doesn't contain a key your agent offers: you would be
# unable to log back in to fix a bad push. --force skips this.
if ((!force)); then
  match=0
  while read -r type blob _; do
    [[ -n $blob ]] && grep -qF "$type $blob" "$keys" && match=1 && break
  done < <(ssh-add -L 2>/dev/null || true)
  if ((!match)); then
    echo "none of your agent's keys is in the rendered file; refusing (use --force)" >&2
    exit 1
  fi
fi

if ((${#hosts[@]} == 0)); then
  mapfile -t hosts < <(
    cat ~/.ssh/config ~/.ssh/config.d/* 2>/dev/null |
      awk 'tolower($1) == "host" { for (i = 2; i <= NF; i++) if ($i !~ /[*?!]/) print $i }' |
      sort -u
  )
fi

is_excluded() {
  local h
  for h in "${excluded[@]}"; do [[ $1 == "$h" ]] && return 0; done
  return 1
}

sshopts=(-o BatchMode=yes -o ConnectTimeout=5)
failed=0
echo "$nkeys keys; $([[ $apply == 1 ]] && echo APPLY || echo 'dry run, pass --apply to write')"

for h in "${hosts[@]}"; do
  if is_excluded "$h"; then
    printf '%-28s skipped (excluded)\n' "$h"
    continue
  fi

  # A missing remote file reads as empty, so only a connection failure errors.
  if ! ssh "${sshopts[@]}" "$h" 'cat ~/.ssh/authorized_keys 2>/dev/null || true' >"$remote"; then
    printf '%-28s UNREACHABLE\n' "$h"
    failed=1
    continue
  fi

  if cmp -s "$remote" "$keys"; then
    printf '%-28s up to date\n' "$h"
    continue
  fi

  if ((!apply)); then
    printf '%-28s would update\n' "$h"
    continue
  fi

  # Write beside the target, keep one backup, then rename into place.
  if ssh "${sshopts[@]}" "$h" 'umask 077; mkdir -p ~/.ssh &&
      cat >~/.ssh/authorized_keys.new &&
      { [ ! -f ~/.ssh/authorized_keys ] || cp -p ~/.ssh/authorized_keys ~/.ssh/authorized_keys.bak; } &&
      mv ~/.ssh/authorized_keys.new ~/.ssh/authorized_keys' <"$keys" &&
    ssh "${sshopts[@]}" -o ControlPath=none "$h" true; then
    printf '%-28s updated\n' "$h"
  else
    printf '%-28s FAILED (previous file, if any, is ~/.ssh/authorized_keys.bak)\n' "$h"
    failed=1
  fi
done

exit "$failed"
