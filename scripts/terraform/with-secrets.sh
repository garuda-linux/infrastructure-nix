# shellcheck shell=bash
# with-secrets <stack> <command...>: runs it with secrets/terraform-{common,<stack>}.yaml in the environment.

[ $# -ge 2 ] || {
  echo "usage: with-secrets <stack> <command> [args...]" >&2
  exit 1
}

secrets="$(git rev-parse --show-toplevel)/secrets"
stack="$1"
shift

# Read the dotenv output without shell evaluation, so values may contain any characters.
for file in "$secrets/terraform-common.yaml" "$secrets/terraform-$stack.yaml"; do
  env="$(sops decrypt --output-type dotenv "$file")"
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    export "${line%%=*}=${line#*=}"
  done <<<"$env"
done

exec "$@"
