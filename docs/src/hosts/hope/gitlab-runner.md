# gitlab-runner (hope)

This container runs the NixOS GitLab runners `hope-nix-caching`, `hope-nix-privileged` and `hope-chaotic`. The two
Nix runners build through the nix-daemon of the container, so their jobs share one Nix store and do not download the
same paths again.

## Runners

| Runner                | Tags             | Mode                                                                                                                                                                         |
| --------------------- | ---------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `hope-nix-caching`    | `nix`            | Unprivileged. Docker remaps the job root to an unprivileged UID (`userns-remap = "dockremap"`), so jobs talk to the nix-daemon as untrusted users. No `/dev/kvm` in the job. |
| `hope-nix-privileged` | `nix-privileged` | Privileged, no user namespace remapping (`--docker-userns host`), with `/dev/kvm`. Jobs run as root. Protected.                                                              |
| `hope-chaotic`        | none (untagged)  | Unprivileged plain Docker with `userns-remap`, no Nix store. Runs the CI of `chaotic-aur/pkgbuilds`.                                                                         |

The runners of the `garuda-linux` group are managed in `terraform/stacks/gitlab/data/runners.nix` (see
[Terraform](../../services/terraform.md)), including their tags and access level. `hope-chaotic` belongs to the
`chaotic-aur` group and is registered by hand. Each runner reads its token from `gitlab-runner/runners/<name>`
in `secrets/hope.yaml`.

The pre-build script of the Nix runners installs Nix, git and cacert into every job container.

## Nix expression

```nix
{{#include ../../../../nixos/hosts/hope/gitlab-runner.nix}}
```
