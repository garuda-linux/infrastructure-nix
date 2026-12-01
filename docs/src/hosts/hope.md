# hope

hope is a Hetzner EX44 that runs the CI runners. It takes over the GitHub runner and the NixOS GitLab runners of
[stormwing](stormwing.md). All services and containers of hope are defined in `nixos/hosts/hope.nix` and its
submodules.

## Network

| Item       | Value                   |
| ---------- | ----------------------- |
| IPv4       | `65.108.193.164/26`     |
| IPv6       | `2a01:4f9:1a:95ad::2`   |
| Tailnet IP | `100.100.1.30`          |
| vSwitch IP | `10.0.0.30` (VLAN 4000) |
| SSH port   | `666`                   |

## Host configuration

```nix
{{#include ../../../nixos/hosts/hope.nix}}
```

## Containers/services

- [github-runner](hope/github-runner.md): GitHub Actions runner.
- [gitlab-runner](hope/gitlab-runner.md): NixOS GitLab runners with the shared Nix store.
