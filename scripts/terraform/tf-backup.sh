# shellcheck shell=bash
# tf-backup <dir>: writes every stack's state sops-encrypted to <dir>/<stack>-<time>.tfstate.sops.

[ $# -eq 1 ] || {
  echo "usage: tf-backup <dir>" >&2
  exit 1
}

repo_root="$(git rev-parse --show-toplevel)"
mkdir -p "$1"
out="$(realpath "$1")"
stamp="$(date -u +%Y%m%dT%H%M%SZ)"

for dir in "$repo_root"/terraform/stacks/*/; do
  stack="$(basename "$dir")"
  file="$out/$stack-$stamp.tfstate.sops"
  tf "$stack" state pull |
    sops --config "$repo_root/secrets/.sops.yaml" encrypt --input-type binary --output-type json \
      --filename-override "$stack.tfstate.sops" /dev/stdin >"$file"
  echo "wrote $file" >&2
done
