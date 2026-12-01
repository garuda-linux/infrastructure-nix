# gitlab-runner (hope)

This container runs the NixOS GitLab runners `hope-nix-caching` and `hope-nix-privileged`. Both build through the
nix-daemon of the container, so all jobs share one Nix store and do not download the same paths again.

## Runners

| Runner                | Tag              | Mode                                                                                                                                                   |
| --------------------- | ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `hope-nix-caching`    | `nix`            | Unprivileged. Docker remaps the job root to an unprivileged UID (`userns-remap = "dockremap"`), so jobs talk to the nix-daemon as untrusted users. No `/dev/kvm` in the job. |
| `hope-nix-privileged` | `nix-privileged` | Privileged, no user namespace remapping (`--docker-userns host`), with `/dev/kvm`. Jobs run as root.                                                   |

A job only reaches these runners if its CI configuration sets the tag `nix` or `nix-privileged`.

## Nix expression

```nix
{{#include ../../../../nixos/hosts/hope/gitlab-runner.nix}}
```
