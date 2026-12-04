# gitlab-runner (hope)

This container runs the NixOS GitLab runners `hope-nix-caching`, `hope-nix-privileged` and `hope-chaotic`. The two
Nix runners build through the nix-daemon of the container, so their jobs share one Nix store and do not download the
same paths again.

## Runners

| Runner                | Tag              | Mode                                                                                                                                                   |
| --------------------- | ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `hope-nix-caching`    | `nix`, untagged  | Unprivileged. Docker remaps the job root to an unprivileged UID (`userns-remap = "dockremap"`), so jobs talk to the nix-daemon as untrusted users. No `/dev/kvm` in the job. |
| `hope-nix-privileged` | `nix-privileged` | Privileged, no user namespace remapping (`--docker-userns host`), with `/dev/kvm`. Jobs run as root.                                                   |
| `hope-chaotic`        | none (untagged)  | Unprivileged plain Docker with `userns-remap`, no Nix store. Runs the CI of `chaotic-aur/pkgbuilds`.                                               |

`hope-nix-privileged` only takes jobs with the tag `nix-privileged`. `hope-nix-caching` takes jobs with the tag `nix`
and the untagged jobs of the `garuda-linux` group, which ran on the docker runners of stormwing before. Its pre-build
script installs Nix, git and cacert into every job container. `hope-chaotic` takes the untagged jobs of
`chaotic-aur/pkgbuilds`. Tags and "Run untagged jobs" are set in GitLab, not in this repository: on for
`hope-nix-caching` and `hope-chaotic`, off for `hope-nix-privileged`.

## Nix expression

```nix
{{#include ../../../../nixos/hosts/hope/gitlab-runner.nix}}
```
