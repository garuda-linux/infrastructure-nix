#!/usr/bin/env bash
# config-diff.sh <base-rev>: the diff of every stack's rendered config.tf.json against <base-rev>.
set -euo pipefail

[ $# -eq 1 ] || {
  echo "usage: config-diff.sh <base-rev>" >&2
  exit 1
}
base_rev="$1"
repo_root="$(git rev-parse --show-toplevel)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

for dir in "$repo_root"/terraform/stacks/*/; do
  stack="$(basename "$dir")"
  jq -S . "$(nix build --no-link --print-out-paths "$repo_root#terraform-$stack")" >"$tmp/head.json"
  # A stack the base does not have yet counts as empty.
  if base="$(nix build --no-link --print-out-paths "git+file://$repo_root?rev=$base_rev#terraform-$stack")"; then
    jq -S . "$base" >"$tmp/base.json"
  else
    echo '{}' >"$tmp/base.json"
  fi
  echo "### $stack"
  diff -u --label base --label head "$tmp/base.json" "$tmp/head.json" || true
done
