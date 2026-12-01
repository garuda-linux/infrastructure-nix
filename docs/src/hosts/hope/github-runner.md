# github-runner (hope)

This container runs the GitHub Actions runner of the `chaotic-cx` organization with the label `nyxbuilder`. The
runner is the `myoung34/github-runner` Docker image, started by the `compose-runner-github-runner` unit. Every job
gets a fresh runner (`EPHEMERAL: true`).

The container is untrusted and does not get the regular Garuda configuration. To get a shell, run
`nixos-container root-login github-runner` on [hope](../hope.md).

## Restarting the runner

```bash
sudo systemctl restart compose-runner-github-runner
```

## Nix expression

```nix
{{#include ../../../../nixos/hosts/hope/github-runner.nix}}
```

### Docker containers

```yaml
{{#include ../../../../compose/github-runner/compose.yml}}
```
