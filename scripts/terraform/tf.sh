# shellcheck shell=bash
# tf <stack> <tofu args...>: runs tofu in terraform/.build/<stack> with the rendered stack and its sops secrets.

repo_root="$(git rev-parse --show-toplevel)"
stacks="$repo_root/terraform/stacks"

[ $# -ge 2 ] && [ -f "$stacks/$1/default.nix" ] || {
  echo "usage: tf <stack> <tofu args...>" >&2
  echo "stacks: $(cd "$stacks" && for d in */default.nix; do printf '%s ' "${d%/default.nix}"; done)" >&2
  exit 1
}
stack="$1"
shift
stack_dir="$stacks/$stack"
work_dir="$repo_root/terraform/.build/$stack"

# The flake only holds tracked files: an untracked or deleted file would silently drop its objects.
stray="$(
  git -C "$repo_root" ls-files --others --deleted --exclude-standard -- terraform
  git -C "$repo_root/secrets" ls-files --others --deleted --exclude-standard --full-name -- terraform | sed 's|^|secrets/|'
)"
[ -z "$stray" ] || {
  echo "tf: untracked or deleted files, stage them first:" >&2
  echo "$stray" >&2
  exit 1
}

case "$1" in
apply | destroy)
  if [ -z "${TF_ALLOW_DIRTY:-}" ]; then
    git -C "$repo_root" fetch --quiet origin main
    [ -z "$(git -C "$repo_root" status --porcelain --untracked-files=no)" ] &&
      [ "$(git -C "$repo_root" rev-parse HEAD)" = "$(git -C "$repo_root" rev-parse FETCH_HEAD)" ] || {
        echo "tf: $1 needs a clean tree at origin/main (TF_ALLOW_DIRTY=1 overrides)" >&2
        exit 1
      }
  fi
  ;;
esac

config="$(nix build --no-link --print-out-paths "$repo_root#terraform-$stack")"
mkdir -p "$work_dir"

# Removed resources lose prevent_destroy, so dropped objects are caught against the last run's config.
if [ -e "$work_dir/config.tf.json" ] && [ -z "${TF_ALLOW_REMOVE:-}" ]; then
  removed="$(jq -rn --slurpfile old "$work_dir/config.tf.json" --slurpfile new "$config" '
    def protected:
      [.resource // {} | to_entries[]
        | select(.key | IN("github_repository", "github_team", "gitlab_group", "gitlab_project", "hcloud_storage_box"))
        | .key as $type | .value | keys[] | "\($type).\(.)"];
    ($old[0] | protected) - ($new[0] | protected) | .[]')"
  [ -z "$removed" ] || {
    echo "tf: removed since the last run (TF_ALLOW_REMOVE=1 overrides):" >&2
    echo "$removed" >&2
    exit 1
  }
fi

ln -sf "$config" "$work_dir/config.tf.json"
ln -sf "$stack_dir/versions.tf" "$work_dir/versions.tf"
ln -sf "$stack_dir/.terraform.lock.hcl" "$work_dir/.terraform.lock.hcl"

cd "$work_dir"

# tofu replaces a symlinked lock file when it changes. Write it back and link it again.
set +e
with-secrets "$stack" tofu "$@"
rc=$?
set -e
lock="$work_dir/.terraform.lock.hcl"
if [ -f "$lock" ] && [ ! -L "$lock" ]; then
  mv -f "$lock" "$stack_dir/.terraform.lock.hcl"
  ln -sf "$stack_dir/.terraform.lock.hcl" "$lock"
fi
exit "$rc"
