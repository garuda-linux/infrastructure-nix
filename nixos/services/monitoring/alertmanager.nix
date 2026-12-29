{
  config,
  lib,
  ...
}:
let
  cfg = config.garuda.monitoring;
in
{
  options.garuda.monitoring.prometheus.alertmanager = with lib; {
    enable = mkEnableOption "Enable Alertmanager";

    port = mkOption {
      default = 9093;
      type = types.port;
      description = mdDoc ''
        The port for Alertmanager to listen on.
      '';
    };

    environmentFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      example = "/root/alertmanager.env";
      description = mdDoc ''
        File to load as environment file. Environment variables
        from this file will be interpolated into the config file
        using envsubst with this syntax:
        `$ENVIRONMENT ''${VARIABLE}`

        Required variables:
        - TELEGRAM_BOT_TOKEN (if telegram enabled)
        - EMAIL_PASSWORD (if email enabled)
        - DRAGONEYE_WEBHOOK_SECRET (if dragoneye enabled)
        - HEALTHCHECKS_UUID (if healthchecks enabled)
      '';
    };

    webhookUrl = mkOption {
      default = null;
      type = types.nullOr types.str;
      description = mdDoc ''
        Optional webhook URL for default receiver.
      '';
    };

    telegram = {
      enable = mkEnableOption "Enable Telegram notifications";

      chatId = mkOption {
        default = 595698043;
        type = types.int;
        description = mdDoc ''
          Telegram chat ID to send alerts to. Not sensitive, so this
          lives in the config directly instead of the environment file
          (Alertmanager validates the config at build time, where
          environment variables are not available).
        '';
      };

      apiUrl = mkOption {
        default = "https://api.telegram.org";
        type = types.str;
        description = mdDoc ''
          Telegram API URL.
        '';
      };

      parseMode = mkOption {
        default = "HTML";
        type = types.enum [
          "MarkdownV2"
          "Markdown"
          "HTML"
        ];
        description = mdDoc ''
          Parse mode for Telegram message.
        '';
      };
    };

    healthchecks.enable = mkEnableOption "Ping healthchecks.io while alerting works";

    dragoneye = {
      enable = mkEnableOption "the relay of the DragonEye app (push notifications and alert history)";

      port = mkOption {
        default = 8099;
        type = types.port;
        description = mdDoc ''
          The port for the relay to listen on. The default of the relay (9095)
          is also the default gRPC port of Loki.
        '';
      };

      webhookSecretFile = mkOption {
        type = types.path;
        example = "/run/secrets/dragoneye-webhook-secret";
        description = mdDoc ''
          File with the secret that Alertmanager sends to the relay
          (at least 32 characters). Must match DRAGONEYE_WEBHOOK_SECRET
          of Alertmanager.
        '';
      };

      fcmServiceAccountFile = mkOption {
        type = types.path;
        example = "/run/secrets/fcm-service-account.json";
        description = mdDoc ''
          Firebase service-account JSON key.
        '';
      };

      fcmAppFile = mkOption {
        type = types.path;
        example = "/run/secrets/google-services.json";
        description = mdDoc ''
          google-services.json of the Android app
          org.dr460nf1r3.dragoneye in the same Firebase project.
        '';
      };
    };

    email = {
      enable = mkEnableOption "Enable email notifications";

      to = mkOption {
        type = types.str;
        description = mdDoc ''
          Email address to send alerts to.
        '';
      };

      from = mkOption {
        type = types.str;
        description = mdDoc ''
          Sender email address.
        '';
      };

      smarthost = mkOption {
        type = types.str;
        description = mdDoc ''
          SMTP server address (host:port).
        '';
      };

      authUsername = mkOption {
        type = types.str;
        description = mdDoc ''
          SMTP username.
        '';
      };
    };
  };

  config = lib.mkIf (cfg.enable && cfg.prometheus.enable && cfg.prometheus.alertmanager.enable) {
    services.dragoneye-relay = lib.mkIf cfg.prometheus.alertmanager.dragoneye.enable {
      enable = true;
      host = "0.0.0.0";
      inherit (cfg.prometheus.alertmanager.dragoneye) port webhookSecretFile;
      alertmanagerUrl = "http://127.0.0.1:${toString cfg.prometheus.alertmanager.port}";
      fcm = {
        serviceAccountFile = cfg.prometheus.alertmanager.dragoneye.fcmServiceAccountFile;
        appFile = cfg.prometheus.alertmanager.dragoneye.fcmAppFile;
      };
    };

    services.prometheus.alertmanager = {
      inherit (cfg.prometheus.alertmanager) enable;
      inherit (cfg.prometheus.alertmanager) port;
      inherit (cfg.prometheus.alertmanager) environmentFile;
      configuration = {
        global = {
          resolve_timeout = "5m";
        };
        route = {
          receiver = "garuda";
          group_by = [
            "alertname"
            "instance"
          ];
          group_wait = "30s";
          group_interval = "5m";
          repeat_interval = "4h";
          # Host-global alerts keep firing notifications, drop the recovered spam
          routes =
            let
              lowSeverity = {
                matchers = [ ''severity=~"warning|info"'' ];
                repeat_interval = "24h";
              };
            in
            [
              {
                matchers = [ ''alertname="Watchdog"'' ];
                receiver = "watchdog";
                group_wait = "0s";
                group_interval = "1m";
                repeat_interval = "5m";
              }
            ]
            # continue = true lets the alert also reach the Telegram routes below
            ++ lib.optional cfg.prometheus.alertmanager.dragoneye.enable {
              receiver = "dragoneye";
              continue = true;
            }
            ++ [
              {
                matchers = [ ''scope="host"'' ];
                receiver = "garuda-no-resolved";
                routes = [ lowSeverity ];
              }
              lowSeverity
              # The parent receiver is only used if no route matched, and dragoneye already did
              { receiver = "garuda"; }
            ];
        };
        # nspawn containers share the host kernel, so host-global metrics
        # (meminfo, vmstat, /proc/stat, /sys, ...) read identically inside
        # every container. Container-local rules are not inhibited.
        inhibit_rules = [
          {
            source_matchers = [
              ''scope="host"''
              ''job="node-hosts"''
            ];
            target_matchers = [
              ''scope="host"''
              ''job=~"node-.+-containers"''
            ];
            equal = [ "alertname" ];
          }
        ]
        # A critical alert mutes the warning about the same problem
        ++
          lib.mapAttrsToList
            (critical: warning: {
              source_matchers = [ ''alertname="${critical}"'' ];
              target_matchers = [ ''alertname="${warning}"'' ];
              equal = [
                "instance"
                "device"
                "repository"
              ];
            })
            {
              BorgmaticBackupStale = "BorgmaticBackupMissed";
              HostCpuTooHot = "HostCpuThermalThrottling";
              HostOutOfDiskSpace = "HostDiskMayFillIn24Hours";
              PostgresqlMaxConnectionsReached = "PostgresqlTooManyConnections";
              SMARTDeviceTemperatureCritical = "SMARTDeviceTemperatureWarning";
              SMARTDeviceTemperatureOverTripValue = "SMARTDeviceTemperatureNearingTripValue";
            };
        receivers =
          let
            mkGarudaReceiver = name: sendResolved: {
              inherit name;
              webhook_configs = lib.optional (cfg.prometheus.alertmanager.webhookUrl != null) {
                url = cfg.prometheus.alertmanager.webhookUrl;
                send_resolved = sendResolved;
              };
              telegram_configs = lib.optional cfg.prometheus.alertmanager.telegram.enable {
                bot_token = "$TELEGRAM_BOT_TOKEN";
                send_resolved = sendResolved;
                chat_id = cfg.prometheus.alertmanager.telegram.chatId;
                api_url = cfg.prometheus.alertmanager.telegram.apiUrl;
                parse_mode = cfg.prometheus.alertmanager.telegram.parseMode;
                message = ''
                  {{- define "garuda.alert" -}}
                  <b>{{ .Labels.alertname }}</b>{{ with .Annotations.summary }}
                  {{ . }}{{ end }}{{ with .Labels.instance }}
                  <b>Instance:</b> {{ . }}{{ end }}{{ with .Labels.name }}
                  <b>Name:</b> {{ . }}{{ end }}{{ with .Labels.device }}
                  <b>Device:</b> {{ . }}{{ end }}{{ with .Labels.repository }}
                  <b>Repository:</b> {{ . }}{{ end }}{{ with .Labels.severity }}
                  <b>Severity:</b> {{ . }}{{ end }}{{ with .Labels.state }}
                  <b>State:</b> {{ . }}{{ end }}
                  {{ end -}}
                  {{ if .Alerts.Firing -}}
                  🚨 <b>Alert Firing:</b>
                  {{ range .Alerts.Firing }}{{ template "garuda.alert" . }}
                  {{ end }}{{ end -}}
                  {{ if .Alerts.Resolved -}}
                  ✅ <b>Recovered:</b>
                  {{ range .Alerts.Resolved }}{{ template "garuda.alert" . }}
                  {{ end }}{{ end -}}
                '';
              };
              email_configs = lib.optional cfg.prometheus.alertmanager.email.enable {
                inherit (cfg.prometheus.alertmanager.email) to;
                send_resolved = sendResolved;
                inherit (cfg.prometheus.alertmanager.email) from;
                inherit (cfg.prometheus.alertmanager.email) smarthost;
                auth_username = cfg.prometheus.alertmanager.email.authUsername;
                auth_password = "$EMAIL_PASSWORD";
              };
            };
          in
          [
            (mkGarudaReceiver "garuda" true)
            (mkGarudaReceiver "garuda-no-resolved" false)
            {
              name = "watchdog";
              webhook_configs = lib.optional cfg.prometheus.alertmanager.healthchecks.enable {
                url = "https://hc-ping.com/$HEALTHCHECKS_UUID";
                send_resolved = false;
              };
            }
          ]
          ++ lib.optional cfg.prometheus.alertmanager.dragoneye.enable {
            name = "dragoneye";
            webhook_configs = [
              {
                url = "http://127.0.0.1:${toString cfg.prometheus.alertmanager.dragoneye.port}/api/v1/webhook/alertmanager";
                send_resolved = true;
                http_config.authorization.credentials = "$DRAGONEYE_WEBHOOK_SECRET";
              }
            ];
          };
      };
    };

    services.prometheus.alertmanagers = [
      {
        static_configs = [
          {
            targets = [ "127.0.0.1:${toString cfg.prometheus.alertmanager.port}" ];
          }
        ];
      }
    ];
  };
}
