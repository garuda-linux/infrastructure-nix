# openqa (aerialis)

## General

[openQA](https://open.qa) at [openqa.garudalinux.org](https://openqa.garudalinux.org) tests the ISOs of [image-builder](https://gitlab.com/garuda-linux/tools/image-builder). 
The `openqa:<edition>` job of its ISO pipeline is the gate before `publish:<edition>`, see `docs/ci.md` of image-builder.

### Container explanations

- **webui**: the openQA web UI, scheduler, websockets, gru and livehandler with Apache in one container (`openqa_webui` image without `MODE`). The database is `openqa` in the [postgres](postgres.md) container.

## Resource limits

aerialis runs no openQA workers. The web services of aerialis come first. The nspawn container caps the web UI:

| Setting      | Value     |
| ------------ | --------- |
| `CPUQuota`   | 8 threads |
| `MemoryHigh` | 18 GiB    |
| `MemoryMax`  | 20 GiB    |
| `CPUWeight`  | 10        |
| `IOWeight`   | 10        |

## Data

`/data_2/containers/openqa` on the host (`/var/lib/openqa-data` in the container): `factory` (ISOs and disk images), `testresults`, `images` and `tests`. Not backed up. The database is in the borgmatic dumps of postgres.

openQA cleans up after each job (`[minion_task_triggers]`): results after 90 days, untracked assets after 7 days, assets of a job group above 60 GiB.

## Authentication

openQA accepts any GitLab account. web-front therefore puts `/login` behind [oauth2-proxy](https://oauth2-proxy.github.io/oauth2-proxy/), which only lets members of the GitLab group `garuda-linux` through (the same GitLab application, which also needs the scopes `openid` and `email` and the callback `https://openqa.garudalinux.org/oauth2/callback`). Everything else, including `/api`, stays public.

The image-builder pipeline uses an API key, created under _Manage API keys_.

## Restarting containers

```bash
sudo systemctl restart compose-runner-openqa
```

## Nix expression

```nix
{{#include ../../../../nixos/hosts/aerialis/openqa.nix}}
```

### Docker containers

```yaml
{{#include ../../../../compose/openqa/compose.yml}}
```
