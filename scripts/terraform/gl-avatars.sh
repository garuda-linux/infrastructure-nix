# shellcheck shell=bash
# gl-avatars: uploads terraform/stacks/gitlab/avatars/<username>.png as the avatar of each service account.
# Neither the provider nor the service account API sets avatars, only PUT /user/avatar as the account itself.

[ $# -eq 0 ] || {
  echo "usage: gl-avatars" >&2
  exit 1
}
repo_root="$(git rev-parse --show-toplevel)"
tokens="$(tf gitlab output -json service_account_tokens)"

for png in "$repo_root"/terraform/stacks/gitlab/avatars/*.png; do
  user="$(basename "$png" .png)"
  token="$(jq -r --arg user "$user" '.[$user] // empty' <<<"$tokens")"
  [ -n "$token" ] || {
    echo "gl-avatars: $user has no token with the api scope in the state" >&2
    exit 1
  }
  curl -fsS -X PUT --header @<(printf 'PRIVATE-TOKEN: %s\n' "$token") --form "avatar=@$(realpath "$png")" \
    "${GITLAB_URL:-https://gitlab.com}/api/v4/user/avatar" >/dev/null
  echo "gl-avatars: set the avatar of $user" >&2
done
