# Monitoring

Our monitoring stack is self-hosted and lives in `nixos/services/monitoring`. It replaced the previous Netdata setup,
which kept only a few GB per host and offered no central alerting.

## Components

| Component             | Purpose                             | Port  |
| --------------------- | ----------------------------------- | ----- |
| Prometheus            | Metric storage and alert evaluation | 9090  |
| Alertmanager          | Alert routing (Telegram)            | 9093  |
| Grafana               | Dashboards                          | 3010  |
| Loki                  | Log storage                         | 3030  |
| node_exporter         | Host and container metrics          | 3021  |
| Fluent Bit            | Ships container/host logs to Loki   | -     |
| smartctl_exporter     | Disk health                         | 9633  |
| borgmatic_exporter    | Backup age, size and archive count  | 9996  |
| nginx_exporter        | Web frontend metrics                | 9113  |
| redis_exporter        | Chaotic-AUR Redis                   | 9121  |
| postfix_exporter      | Mail queue and delivery             | 9154  |
| dovecot (OpenMetrics) | Mail auth/IMAP/delivery metrics     | 9900  |
| GitLab runner metrics | CI runner                           | 9252  |
| cloudflared metrics   | Tunnel metrics                      | 20241 |
| cloudflare_exporter   | Cloudflare zone/worker analytics   | 9333  |

Everything runs in the `monitoring` container on aerialis (`10.0.5.100`). Hosts and containers opt in with
`garuda.monitoring`; the port numbers above are all defined once in `garuda-lib.monitoring.ports`.

Not every endpoint belongs to a dedicated exporter: Dovecot is scraped through its built-in stats listener, which
serves OpenMetrics on port 9900. Endpoints like this are declared with
`garuda.monitoring.prometheus.applicationTargets`, which also covers the postfix and redis exporters.

Prometheus retention is bounded by `garuda.monitoring.prometheus.retentionTime` and `retentionSize`.
Loki is bounded by `garuda.monitoring.loki.retentionPeriod`.

## How the pieces reach each other

Every host runs its own `10.0.5.0/24` container bridge, so the monitoring container cannot reach the containers of
stormwing and hope at all. These remote hosts are listed in `garuda-lib.monitoring.remoteHosts` and publish their
containers on their own Tailnet IP (`garuda-lib.mkRemoteHostTunnels`):

- each container's node_exporter is proxied on `31000 + last octet of the container IP` (`nodeProxies`), scraped
  by the `node-<host>-containers` job
- the GitLab runner metrics of hope and stormwing are proxied on 39252, stormwing's web-front cloudflared metrics on 32041
  (`serviceProxies`)
- container logs are shipped to the bridge address and relayed by the `loki-relay` unit to `aerialis:3030`, where
  `loki-tailnet-proxy` forwards them into the monitoring container

Container names that exist on more than one host get the host appended to their `instance` label, for example
`web-front-aerialis` and `web-front-stormwing`.

The Chaotic-AUR mirrors are scraped over the Tailnet using MagicDNS short names, which is why the monitoring
container runs its own tailscaled instead of going through a proxy on the host.

## Grafana

Dashboards live in `nixos/services/monitoring/dashboards` and are provisioned into the main organization.
Datasource uids are pinned, because the dashboards reference them by uid.

Fly.io's managed Prometheus is provisioned as an extra datasource in the main organization, authenticated with
the `grafana/fly_token` sops secret.

Grafana has no provisioning support for organizations, and it refuses to start when provisioning targets one
that does not exist yet. The `grafana-organizations` unit therefore creates any missing organization listed
in `nixos/services/monitoring/grafana.nix` through the Admin API.

GitLab logins get their role in the main organization from the teams in `terraform/stacks/gitlab/data/teams.nix`:

| Team               | Role   |
| ------------------ | ------ |
| `devops`           | Admin  |
| `core`, `founders` | Viewer |

The [DragonEye](https://github.com/dr460nf1r3/dragoneye) app sends the ID token of a public GitLab application, which
Grafana accepts through `[auth.jwt]`. The roles are the same, but a GitLab user without one of these teams is refused.

## Alerting

Alert rules live in `nixos/services/monitoring/prometheus-rules/` (node-exporter, nginx-exporter, postgres-exporter,
smartctl-exporter, borgmatic and self-monitoring rules). Alertmanager delivers firing and resolved alerts to Telegram
as of right now. It can of course be extended to other channels as well.

nspawn containers share the host kernel, so kernel-global metrics (`/proc/meminfo`, `/proc/vmstat`, `/proc/stat`,
`/sys`, ...) are identical inside a container and its host. Rules backed by those metrics are tagged
`scope = "host"`, and Alertmanager inhibits the duplicate alert from the `node-*-containers` jobs while the host's own
alert keeps firing. Container-local rules (filesystem, systemd, network, conntrack) deliberately carry no such label,
so a genuine container-only problem is still reported.

### DragonEye relay

All alerts except `Watchdog` also go to the DragonEye relay (`dragoneye.garudalinux.net`), which keeps their history for
30 days and sends push notifications to the app. Each person needs a user of the relay, created as root in the
`monitoring` container:

```sh
dragoneye-relay-user add <name>
```

The command prints the relay token for the app. The profile in the app needs these values:

| Setting           | Value                                    |
| ----------------- | ---------------------------------------- |
| Grafana URL       | `https://grafana.garudalinux.net`        |
| Issuer URL        | `https://gitlab.com`                     |
| Client ID         | Application ID of the GitLab application |
| Scopes            | `openid profile email`                   |
| Token for Grafana | ID token                                 |
| Relay URL         | `https://dragoneye.garudalinux.net`      |

The GitLab application must not be confidential. It has the redirect URI `org.dr460nf1r3.dragoneye:/oauth2redirect` and
the scopes `openid`, `profile` and `email`. Its application ID is the sops secret `grafana/dragoneye_client_id`.

To restore the history, stop `dragoneye-relay.service`, copy `history-backup.db` to `history.db` (owner
`dragoneye-relay`, mode 600), delete `history.db-wal` and `history.db-shm`, and start the service.

## Adding a host or container

Set `garuda.monitoring` on the host or container. `garuda-lib.mkMonitoring` also adds the units to the the MOTD and
into Fluent Bit's log collection:

```nix
garuda = garuda-lib.mkMonitoring {
  host = "aerialis";
  units = [ "nginx.service" ];
  exporters = [ "nginxExporter" ];
};
```

`exporters` adds exporters on top of the always-enabled node_exporter. `hostInfo = true` additionally exports NixOS
build and version information, which feeds the "Host fleet" panel, and is only set on the two hosts themselves.
