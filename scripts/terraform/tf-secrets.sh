# shellcheck shell=bash
# tf-secrets <stack>: writes the `sops` output of the stack's state into the sops files in secrets/.
# Run it after every apply that replaced a token, then commit the secrets repository and deploy the hosts.

[ $# -eq 1 ] || {
  echo "usage: tf-secrets <stack>" >&2
  exit 1
}
repo_root="$(git rev-parse --show-toplevel)"
export SOPS_CONFIG="$repo_root/secrets/.sops.yaml"

values="$(tf "$1" output -json sops)"
count=0
while IFS= read -r entry; do
  sops set "$repo_root/secrets/$(jq -r '.[0]' <<<"$entry")" "$(jq -r '.[1]' <<<"$entry")" "$(jq -c '.[2]' <<<"$entry")"
  count=$((count + 1))
done < <(jq -c 'to_entries[] | .key as $file | .value | to_entries[]
  | [$file, (.key | split("/") | map("[\(tojson)]") | join("")), .value]' <<<"$values")
echo "tf-secrets: wrote $count values. Check them with git -C secrets diff, then commit." >&2
