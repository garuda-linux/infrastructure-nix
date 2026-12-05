# hope

hope is a Hetzner EX44 that runs the GitHub runner and the NixOS GitLab runners and serves the image-builder ISOs. All services and containers of
hope are defined in `nixos/hosts/hope.nix` and its submodules.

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
- [web-front](hope/web-front.md): serves the image-builder ISOs at `image-builder.garudalinux.org`.
