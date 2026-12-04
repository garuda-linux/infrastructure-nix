# iso-runner (stormwing)

This container is a dedicated builder for Garuda Linux ISO images, providing a reproducible build environment.

## General

This container is used to build our ISO via a Docker container.
The GitHub runner it used to provide runs on [hope](../hope/github-runner.md) now.

## Nix expression

```nix
{{#include ../../../../nixos/hosts/stormwing/iso-runner.nix}}
```
