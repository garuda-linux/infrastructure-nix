# gitlab-runner (stormwing)

This container runs the NixOS GitLab runners of the `garuda-linux/firedragon` group, which build the FireDragon
browser.

## Runners

| Runner                      | Tags                  | Mode                                                                                                            |
| --------------------------- | --------------------- | --------------------------------------------------------------------------------------------------------------- |
| `stormwing-firedragon`      | `firedragon`, `build` | Unprivileged plain Docker with `userns-remap`, one job at a time.                                               |
| `stormwing-firedragon-dind` | `firedragon`, `dind`  | Privileged Docker-in-Docker, no user namespace remapping (`--docker-userns host`). Jobs run as root. Protected. |

A FireDragon build takes one to two hours, so `stormwing-firedragon` runs one job at a time and the other builds of a
pipeline wait in the queue.

A job on `stormwing-firedragon-dind` must declare `services: [docker:dind]`. The runner sets `DOCKER_HOST` to
`tcp://docker:2376` and adds the TLS variables, but the job has no host Docker socket, so without the service every
`docker` command fails to connect. The runner is protected and only takes jobs on protected branches and tags. A
pipeline on an unprotected tag stays pending at `make-image`.

Both runners are managed in `terraform/stacks/gitlab/data/runners.nix` (see [Terraform](../../services/terraform.md))
and read their tokens from `gitlab-runner/runners/<name>` in `secrets/stormwing.yaml`.

The runner metrics are exposed on port `9252` and published on stormwing's Tailnet IP for Prometheus (see
[Monitoring](../../services/monitoring.md)).

## Nix expression

```nix
{{#include ../../../../nixos/hosts/stormwing/gitlab-runner.nix}}
```
