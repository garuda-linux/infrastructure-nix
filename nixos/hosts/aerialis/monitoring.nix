{
  config,
  lib,
  garuda-lib,
  sources,
  ...
}:
let
  mon = garuda-lib.monitoring;

  units = [
    "grafana.service"
    "prometheus.service"
    "alertmanager.service"
    "dragoneye-relay.service"
    "prometheus-tailscale-exporter.service"
    "loki.service"
  ];

  # Only the failed and activating states are used, the others are 60% of the unit series
  metric_relabel_configs = [
    {
      source_labels = [
        "__name__"
        "state"
      ];
      regex = "node_systemd_unit_state;(active|inactive|deactivating)";
      action = "drop";
    }
  ];
in
{
  imports = sources.defaultModules ++ [
    ../../modules
  ];

  # Own Tailnet identity so Prometheus scrapes mirrors/hosts directly
  # via MagicDNS instead of socat hairpins on the host.
  services.garuda-tailscale.enable = true;

  garuda.monitoring = {
    enable = true;

    domain = "grafana.garudalinux.net";
    baseDomain = "garudalinux.net";

    buildQueue.enable = true;

    grafana.enable = true;

    prometheus = {
      enable = true;
      port = mon.ports.prometheus;

      alertmanager = {
        enable = true;
        port = mon.ports.alertmanager;
        environmentFile = config.sops.templates."alertmanager-env".path;
        telegram.enable = true;
        healthchecks.enable = true;
        dragoneye = {
          enable = true;
          port = mon.ports.dragoneyeRelay;
          webhookSecretFile = config.sops.secrets."monitoring/fcm_relay_secret".path;
          fcmServiceAccountFile = config.sops.secrets."monitoring/fcm_service_account".path;
          fcmAppFile = config.sops.secrets."monitoring/fcm_app".path;
        };
      };

      inherit (mon) smartctlTargets;

      inherit (mon) borgmaticTargets;

      nodeExporter = {
        enable = true;
        port = mon.ports.nodeExporter;
      };

      postgresExporter = {
        enable = true;
        environmentFile = config.sops.templates."postgres-exporter-env".path;
      };

      tailscaleExporter = {
        enable = true;
        port = 9813;
        environmentFile = config.sops.templates."tailscale-exporter-env".path;
      };

      cloudflareExporter = {
        enable = true;
        port = mon.ports.cloudflareExporter;
        environmentFile = config.sops.templates."cloudflare-exporter-env".path;

        # Per colocation per host breakdowns peak at ~16k series each
        extraFlags = [
          "--metrics_denylist=cloudflare_zone_colocation_visits,cloudflare_zone_colocation_edge_response_bytes,cloudflare_zone_colocation_requests_total"
        ];
      };

      applicationTargets = [
        {
          name = "dovecot";
          instance = "mail";
          address = mon.aerialisContainers.mail;
          port = mon.ports.dovecotMetrics;
        }
        {
          name = "postfix";
          instance = "mail";
          address = mon.aerialisContainers.mail;
          port = mon.ports.postfixExporter;
        }
        {
          name = "redis";
          instance = "chaotic-backend";
          address = mon.aerialisContainers.chaotic-backend;
          port = mon.ports.redisExporter;
        }
      ];

      scrapeConfigs = [
        {
          job_name = "node-hosts";
          inherit metric_relabel_configs;
          static_configs = map (t: {
            targets = [ t.target ];
            labels = {
              instance = t.name;
            };
          }) mon.nodeHostTargets;
        }
        {
          job_name = "node-aerialis-containers";
          inherit metric_relabel_configs;
          static_configs = map (t: {
            targets = [ t.target ];
            labels = {
              inherit (t) instance;
            };
          }) mon.nodeContainerTargets;
        }
      ]
      ++ lib.mapAttrsToList (host: targets: {
        job_name = "node-${host}-containers";
        inherit metric_relabel_configs;
        static_configs = map (t: {
          targets = [ t.target ];
          labels = {
            inherit (t) instance;
          };
        }) targets;
      }) mon.remoteNodeContainerTargets
      ++ [
        {
          job_name = "nginx";
          static_configs = map (t: {
            targets = [ t.target ];
            labels = {
              instance = t.name;
            };
          }) mon.nginxTargets;
        }
        {
          job_name = "cloudflared";
          static_configs = map (t: {
            targets = [ t.target ];
            labels = {
              instance = t.name;
            };
          }) mon.cloudflaredTargets;
        }
        {
          job_name = "gitlab-runner";
          static_configs = map (t: {
            targets = [ t.target ];
            labels = {
              instance = t.name;
            };
          }) mon.gitlabRunnerTargets;
          scrape_interval = "30s";
        }
        {
          job_name = "node-chaotic-mirrors";
          inherit metric_relabel_configs;
          static_configs = map (m: {
            targets = [ m.target ];
            labels = {
              instance = m.name;
            };
          }) mon.chaoticMirrorTargets;
        }
        {
          job_name = "loki";
          static_configs = [
            {
              targets = [ "127.0.0.1:${toString mon.ports.loki}" ];
              labels = {
                instance = config.networking.hostName;
              };
            }
          ];
        }
        {
          job_name = "alertmanager";
          static_configs = [
            {
              targets = [ "127.0.0.1:${toString mon.ports.alertmanager}" ];
              labels = {
                instance = config.networking.hostName;
              };
            }
          ];
        }
      ];
    };

    loki = {
      enable = true;
      port = mon.ports.loki;
      dataDir = "/var/lib/loki";
    };

    fluent-bit = {
      enable = true;
      lokiAddress = "127.0.0.1";
      lokiPort = mon.ports.loki;
      extraSystemdUnits = units;
    };
  };

  networking.firewall = {
    allowedTCPPorts = with mon.ports; [
      grafana
      loki
      prometheus
      alertmanager
      dragoneyeRelay
    ];
    interfaces."eth0".allowedTCPPorts = [ mon.ports.nodeExporter ];
  };

  sops.secrets."monitoring/healthchecks_uuid" = { };
  sops.secrets."monitoring/telegram_bot_token" = { };
  sops.templates."alertmanager-env" = {
    mode = "0400";
    content = ''
      TELEGRAM_BOT_TOKEN=${config.sops.placeholder."monitoring/telegram_bot_token"}
      DRAGONEYE_WEBHOOK_SECRET=${config.sops.placeholder."monitoring/fcm_relay_secret"}
      HEALTHCHECKS_UUID=${config.sops.placeholder."monitoring/healthchecks_uuid"}
    '';
  };

  sops.secrets."monitoring/fcm_app" = {
    restartUnits = [ "dragoneye-relay.service" ];
  };
  sops.secrets."monitoring/fcm_relay_secret" = {
    restartUnits = [ "dragoneye-relay.service" ];
  };
  sops.secrets."monitoring/fcm_service_account" = {
    restartUnits = [ "dragoneye-relay.service" ];
  };

  sops.secrets."grafana/gitlab_client_secret" = {
    owner = "grafana";
  };
  sops.secrets."grafana/smtp_password" = {
    owner = "grafana";
  };
  sops.secrets."grafana/secret_key" = {
    owner = "grafana";
  };

  sops.secrets."postgres/netdata" = { };
  sops.templates."postgres-exporter-env" = {
    owner = "postgres-exporter";
    group = "postgres-exporter";
    mode = "0400";
    content = "PGPASSWORD=${config.sops.placeholder."postgres/netdata"}";
  };

  sops.secrets."tailscale/oauth_client_id" = { };
  sops.secrets."tailscale/oauth_client_secret" = { };
  sops.templates."tailscale-exporter-env" = {
    mode = "0400";
    content = ''
      TAILSCALE_TAILNET=${mon.tailnetDomain}
      TAILSCALE_OAUTH_CLIENT_ID=${config.sops.placeholder."tailscale/oauth_client_id"}
      TAILSCALE_OAUTH_CLIENT_SECRET=${config.sops.placeholder."tailscale/oauth_client_secret"}
    '';
  };

  sops.secrets."cloudflare/exporter_api_token" = { };
  sops.templates."cloudflare-exporter-env" = {
    mode = "0400";
    content = ''
      CF_API_TOKEN=${config.sops.placeholder."cloudflare/exporter_api_token"}
    '';
  };

  system.stateVersion = "26.11";
}
