# gitlab-runner (hope)

This container runs the NixOS GitLab runners `hope-nix-caching`, `hope-nix-privileged` and `hope-chaotic`. The two
Nix runners build through the nix-daemon of the container, so their jobs share one Nix store and do not download the
same paths again.

## Runners

| Runner                | Tag              | Mode                                                                                                                                                   |
| --------------------- | ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `hope-nix-caching`    | `nix`            | Unprivileged. Docker remaps the job root to an unprivileged UID (`userns-remap = "dockremap"`), so jobs talk to the nix-daemon as untrusted users. No `/dev/kvm` in the job. |
| `hope-nix-privileged` | `nix-privileged` | Privileged, no user namespace remapping (`--docker-userns host`), with `/dev/kvm`. Jobs run as root.                                                   |
| `hope-chaotic`        | none (untagged)  | Unprivileged plain Docker with `userns-remap`, no Nix store. Runs the CI of `chaotic-aur/pkgbuilds`.                                               |

A job only reaches the Nix runners if its CI configuration sets the tag `nix` or `nix-privileged`. `hope-chaotic`
must have "Run untagged jobs" enabled in GitLab, because the `chaotic-aur/pkgbuilds` jobs set no tags.

## Nix expression

```nix
{{#include ../../../../nixos/hosts/hope/gitlab-runner.nix}}
```
