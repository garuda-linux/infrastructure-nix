# Terraform

OpenTofu configuration of:

- the GitHub organisation [garuda-linux](https://github.com/garuda-linux)
- the GitLab group [garuda-linux](https://gitlab.com/garuda-linux)
- the Cloudflare zones `garudalinux.com`, `garudalinux.net` and `garudalinux.org`
- the Hetzner Storage Box

It is written in Nix and rendered to JSON with [terranix](https://terranix.org).

## Layout

```text
terraform/stacks/<stack>/
├── data/<name>.nix              # the stack's public data, one module per organisation, zone or group
├── options.nix                  # option declarations for the data
└── versions.tf                  # provider pins
terraform/stacks/gitlab/avatars/ # service account avatars, see gl-avatars
secrets/terraform/<stack>/<name>.nix  # the private part of each data file
secrets/terraform-common.yaml    # sops: GitLab state credentials and state passphrase
secrets/terraform-<stack>.yaml   # sops: the tokens of one stack
```

- Each stack has its own GitLab-managed state `<stack>` in
  [garuda-linux/infra-nix](https://gitlab.com/garuda-linux/infra-nix/-/terraform).
- A resource is named after the object's key, with every character outside `[A-Za-z0-9_]` replaced by `_`, for example
  `github_repository.garuda_linux_infra_nix`.
- An unknown option or a wrong type makes `nix build .#terraform-<stack>` fail. Arguments without an option are passed
  through unchecked, so a misspelled one only fails at `tofu validate`.
- A new data file must be added to the `imports` of its stack's `default.nix`.
- infra-nix is public, so everything private goes into `secrets/terraform/<stack>/<name>.nix`: all Cloudflare rulesets,
  and GitHub repositories and GitLab groups and projects that are not public.
- Only objects in the data are managed. Objects created by hand are not reported.

### Stack github

- `github.orgs.<org>` holds `settings`, `members`, `teams` and `repositories`.
- Archived repositories are read-only, so only the repository resource itself is managed.
- Repositories and teams have `prevent_destroy`. Repositories also have `archive_on_destroy`.
- Rulesets are not managed.

The build fails if a team member is not a member of the organisation, if a team repository is missing from
`repositories`, if `allow_forking` is set on a repository that is not private, or if an organisation has fewer than
two admins.

### Stack cloudflare

`cloudflare.zones.<zone>` holds `zone_id`, `records` and `rulesets`. Records are keyed `"<name> <type>"`, with a third
word when name and type repeat, for example `"garudalinux.org TXT spf"`. Rulesets are keyed by phase.

`cloudflare.buckets` in `data/r2.nix` holds the R2 buckets with their lifecycle rules, CORS rules, `r2.dev` access and
custom domains. A setting left at `null` stays unmanaged. Buckets have `prevent_destroy`.

`cloudflare.tokens` in `data/tokens.nix` holds the account API tokens the hosts use: ACME DNS, cache purge, the
exporter and R2. A token is replaced by the first apply 60 days after its creation and expires after 90 days, so
apply at least once a month. If no apply runs for 90 days, the hosts fail their Cloudflare calls until the next apply
and deploy.

### Stack hetzner

`hetzner.storageBoxes.<name>` in `data/storage-boxes.nix` holds the Storage Boxes of the Hetzner project, with their
access settings and snapshot plan. Storage Boxes are served by `api.hetzner.com`, not by the Cloud API, but the
Cloud project token works there: `TF_VAR_hcloud_token` in `secrets/terraform-hetzner.yaml`. The same file holds the
main account passwords as `TF_VAR_storage_box_passwords`, a JSON object keyed by box name. When a password changes
there, the next apply sets it on the box.

A box has `prevent_destroy` and `delete_protection`. Its `ssh_keys` are ignored, because the API cannot change them
and the provider would replace the box, with all its data. Add keys to `.ssh/authorized_keys` on the box instead.

`subaccounts.<host>` creates one subaccount per host, chrooted to `hosts/<host>`, so a host can only reach its own
borgmatic repository. Its password is generated and only needed once, to upload the host's key:

```bash
tf hetzner output -json storage_box_subaccounts
tf hetzner output -json storage_box_subaccount_passwords
```

The dedicated servers are managed in Robot, which the provider does not cover.

### Generated secrets

After an apply that created or replaced a token, write the tokens into the sops files and deploy the hosts that read
them:

```bash
tf-secrets cloudflare
git -C secrets diff
git -C secrets commit -am "chore: rotate cloudflare tokens"
```

The apply deletes the old token, so a host fails its Cloudflare calls until it is deployed.

### Stack gitlab

`gitlab.groups` and `gitlab.projects` are keyed by full path. Groups and projects have `prevent_destroy` and, unless
archived, `archive_on_destroy`.

An archived project must plan no change, because GitLab rejects every update to it with 403. To edit one, unarchive
it in the web interface first, then set `archived = false` in the data. The build fails if an archived project sets
tokens, variables, schedules, hooks, tags or a job token allowlist.

`data/common.nix` holds the values shared by the public and the private data:

- `group` and `project`: the common settings. An entry is `project // { ... }` and lists only what differs.
- `members { owner = [ "login" ]; }`: adds the user id of each login. A new member needs its login and id in the map.
- `branch`: a protected branch that maintainers merge and push to. `force`, `push` and `merge` change that.
- The push rule, the external wiki and the Telegram integration to `@garuda_updates`. The commit message rule accepts
  `<type>(<scope>)!: <subject>` with any scope without spaces, and `Merge ...` and `Revert "..."` subjects. A project
  without wiki or Telegram sets `external_wiki_url = null` or `telegram = null`.

People get access through teams in `data/teams.nix`. Only the owners are direct members of `garuda-linux`. Each team
is a private subgroup of `garuda-linux/teams`, shared to groups and projects with the highest role its members get
there:

```nix
"garuda-linux/teams/firedragon" = {
  members = [ "stefanwimmer128" ];
  groups."garuda-linux/firedragon" = "owner";
};
```

To give someone access, add their login to a team, and to the `members` map in `common.nix` if it is missing. The
build fails if a share names an unknown or archived path, or if a team member is also a direct member of what the team
is shared to.

`data/automation.nix` holds what CI and bots use:

- `gitlab.service_accounts.<username>`: service accounts with their tokens. `garuda-linux-ci` holds one token per
  project for CI pushes and releases. Renovate and the scheduler have their own account.
- `gitlab.teams.<path>.service_accounts`: gives service accounts their project access through a team, like people.
- `variables.<key>` of a project: a CI/CD variable with one of:
  - `token = "<service account>/<token>"`
  - `value`, for values that are not secret, such as `RENOVATE_ALLOWED_COMMANDS`
  - `secret = true`, for a value from outside GitLab. The value is `<project>.<key>` in
    `secrets/terraform-gitlab-ci.yaml`, which the `carlpett/sops` provider decrypts at plan time, so every
    `tf gitlab plan` needs your sops key. Change it with `sops set secrets/terraform-gitlab-ci.yaml '["<project>"]["<key>"]' '"<value>"'`, then apply.

  The Secure Boot keys `SB_*` of image-builder stay unmanaged.
- `schedules.<description>` of a project: a pipeline schedule, owned by the `gitlab.scheduler` account. Set its CI
  inputs in `inputs`, because an apply clears inputs missing from the data.
- `protected_tags.<pattern>` and `job_token_allowlist` of a project.

The `garuda-linux-tf` service account that Terraform runs as stays outside the data. It is a direct Owner of
`garuda-linux`, and its token is `TF_VAR_gitlab_token` in `secrets/terraform-gitlab.yaml`. Managing it from the stack
could demote or rotate the account the stack runs with.

`data/hooks.nix` holds the Transifex webhooks and the `garuda-linux-transifex` account that Transifex uses. The hooks
of Cloudflare Pages, Weblate and devin.ai stay unmanaged.

Every GitLab token is valid for 90 days and is replaced by the first apply in its last 30 days. A CI/CD variable gets
the new value in the same apply. The Transifex token is not a CI/CD variable, so after it rotates, copy it from
`tf gitlab output -json service_account_tokens` into the Transifex GitLab integration.

After adding a service account or changing a picture in `avatars/`, run `gl-avatars`.

`data/runners.nix` holds the group runners with their host, group and tags. Set `protected` for a runner that may
only take jobs on protected branches and tags. Set `untagged` for a runner that also takes jobs without tags.

The apply creates the runner in GitLab, and `tf-secrets gitlab` writes its token to `gitlab-runner/runners/<name>` in
`secrets/<host>.yaml`, where `services.garuda-gitlab-runner` reads it by default. The host picks up the token on its
next deploy. The token only changes when the runner is replaced, for example after a change of its group. A new token
restarts `gitlab-runner.service` and registers all runners of that host again. The old runner managers stay in GitLab
until you delete them.

## Usage

```bash
nix develop
tf <stack> init
tf <stack> plan -out=tfplan
tf <stack> apply tfplan
```

`tf` runs `tofu` in `terraform/.build/<stack>` with the rendered stack and the keys of `secrets/terraform-common.yaml`
and `secrets/terraform-<stack>.yaml` as environment variables. It refuses to run in the following cases:

| Case                                                                                              | Override            |
| ------------------------------------------------------------------------------------------------- | ------------------- |
| Untracked files, or deleted files that are not staged, under `terraform/` or `secrets/terraform/` | Stage the files     |
| `apply` or `destroy` with uncommitted changes, or with a `HEAD` other than `origin/main`          | `TF_ALLOW_DIRTY=1`  |
| A repository, team, group or project of the last run's config is missing from the new one         | `TF_ALLOW_REMOVE=1` |

To remove a repository, team, group or project on purpose, either remove it from the state first with
`tf <stack> state rm <address>`, or let the plan destroy it. A destroyed repository or project is archived, not
deleted.

To review what a change does to the rendered config, run `scripts/terraform/config-diff.sh <base-rev>`. CI does not
print the config, because the job logs are public.

After a provider version bump, update the lock file for all platforms:

```bash
tf <stack> providers lock -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_arm64
```

## State

### Backup

```bash
tf-backup <dir>
```

`tf-backup` writes `<dir>/<stack>-<time>.tfstate.sops` for every stack. Keep `<dir>` outside GitLab. To restore a
backup:

```bash
sops decrypt --input-type json --output-type binary <file> | tf <stack> state push -
```

Without a backup, set `adopt = true` and the `id` on every object, so the next apply imports it. The plan must show
imports only. Remove `adopt` and `id` again after the apply.

### Passphrase rotation

1. In `terraform/stacks/backend.nix`, add a second `key_provider.pbkdf2` and `method.aes_gcm` for the new passphrase.
   Point `state.method` and `plan.method` at the new method, and set `state.fallback.method` and `plan.fallback.method`
   to the old one. Add the new passphrase as a second variable and to `secrets/terraform-common.yaml`.
2. Run `tf <stack> apply` for every stack. This rewrites each state with the new passphrase.
3. Remove the old key provider, method, fallbacks, variable and secret.

`method` and `fallback.method` must stay plain strings such as `"method.aes_gcm.state"`. Otherwise `tofu` fails with
`A single static variable reference is required`.
