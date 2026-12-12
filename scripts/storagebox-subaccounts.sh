#!/usr/bin/env bash
# storagebox-subaccounts.sh [host...]: uploads each host's backup public key to hosts/<host>/.ssh/authorized_keys
# on the Storage Box, as the main account. Run it from the repository root.
set -euo pipefail

hosts=("$@")
[ $# -gt 0 ] || hosts=(aerialis hope stormwing)

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
umask 077

batch=""
for host in "${hosts[@]}"; do
  sops -d --extract '["backup"]["ssh_'"$host"'"]' "secrets/$host.yaml" >"$tmp/$host"
  ssh-keygen -y -f "$tmp/$host" >"$tmp/$host.pub"
  batch+="-mkdir hosts/$host/.ssh
put $tmp/$host.pub hosts/$host/.ssh/authorized_keys
"
done

sftp -P 23 u342919@u342919.your-storagebox.de <<<"$batch"
