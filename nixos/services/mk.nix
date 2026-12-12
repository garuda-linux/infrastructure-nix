{
  config,
  lib,
  pkgs,
  ...
}:
let
  monitoring = config.garuda-lib.monitoring;
  inherit (lib)
    concatStringsSep
    genAttrs
    listToAttrs
    mapAttrs
    nameValuePair
    optional
    optionalAttrs
    optionalString
    recursiveUpdate
    ;

  mkBindMount =
    {
      name,
      hostPath,
      mountPoint,
      readOnly ? false,
    }:
    nameValuePair name {
      inherit hostPath mountPoint;
      isReadOnly = readOnly;
    };

  mkTunnel =
    {
      bind,
      listen,
      target,
      after ? [ "tailscaled.service" ],
      wants ? [ ],
      description ? "Expose port ${toString listen} to Tailnet only",
    }:
    {
      inherit description after wants;
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        ExecStart = "${pkgs.socat}/bin/socat TCP-LISTEN:${toString listen},bind=${bind},fork,reuseaddr TCP:${target}";
        Restart = "always";
        RestartSec = 5;
        DynamicUser = true;
      };
    };

  helpers = rec {
    inherit mkBindMount mkTunnel;

    mkBindMounts = mounts: listToAttrs (map mkBindMount mounts);

    mkForwardPort =
      {
        containerPort,
        hostPort ? containerPort,
        protocol ? "tcp",
      }:
      {
        inherit containerPort hostPort protocol;
      };

    mkNatForward =
      {
        sourcePort,
        destination,
        proto ? "tcp",
      }:
      {
        inherit sourcePort destination proto;
        loopbackIPs = [ config.garuda-lib.dns.${config.networking.hostName} ];
      };

    # Generating both sides at once keeps `requires` and `before` in sync.
    mkContainerOrdering =
      { root, containers }:
      listToAttrs (
        map (c: nameValuePair "container@${c}" { requires = [ "container@${root}.service" ]; }) containers
      )
      // {
        "container@${root}".before = map (c: "container@${c}.service") containers;
      };

    mkSecrets = names: genAttrs names (_: { });

    mkTunnels =
      tunnels: listToAttrs (map (t: nameValuePair t.name (mkTunnel (removeAttrs t [ "name" ]))) tunnels);

    mkTailnetProxy =
      {
        host,
        name,
        container,
        port,
        targetPort ? port,
        description,
      }:
      {
        inherit name description;
        bind = monitoring.tailnetIPs.${host};
        listen = port;
        target = "${(monitoring.hostContainers host).${container}}:${toString targetPort}";
        after = [
          "tailscaled.service"
          "container@${container}.service"
        ];
        wants = [ "container@${container}.service" ];
      };

    mkRemoteHostTunnels =
      host:
      let
        remote = monitoring.remoteHosts.${host};
      in
      optional (remote.containers != { }) {
        name = "loki-relay";
        bind = monitoring.bridge.address;
        listen = monitoring.lokiRelay.listenPort;
        inherit (monitoring.lokiRelay) target;
        after = [ "tailscaled.service" ];
        description = "Relay ${host} container logs to Loki on aerialis";
      }
      ++ map (
        p:
        mkTailnetProxy {
          inherit host;
          name = "node-exporter-${p.name}-tailnet-proxy";
          container = p.name;
          inherit (p) port;
          targetPort = monitoring.ports.nodeExporter;
          description = "Expose ${p.name} node exporter to Tailnet only";
        }
      ) remote.nodeProxies
      ++ map (
        p:
        mkTailnetProxy {
          inherit host;
          name = "service-${p.name}-tailnet-proxy";
          inherit (p) container port targetPort;
          description = "Expose ${p.container} ${toString p.targetPort} to Tailnet only";
        }
      ) remote.serviceProxies;

    mkContainer =
      spec:
      {
        inherit (spec) config ipAddress;
        extraOptions =
          optionalAttrs (spec.mounts or [ ] != [ ]) { bindMounts = mkBindMounts spec.mounts; }
          // optionalAttrs (spec.forwardPorts or [ ] != [ ]) {
            forwardPorts = map mkForwardPort spec.forwardPorts;
          }
          // (spec.nspawn or { })
          // (spec.extraOptions or { });
      }
      // removeAttrs spec [
        "config"
        "ipAddress"
        "mounts"
        "forwardPorts"
        "nspawn"
        "extraOptions"
      ];

    mkContainers =
      {
        dir,
        ips,
        containers,
      }:
      mapAttrs (
        name: spec:
        mkContainer (
          spec
          // {
            ipAddress = ips.${name};
            config = import (dir + "/${name}.nix");
          }
        )
      ) containers;

    # lokiAddress defaults to what a sibling container uses: the aerialis
    # containers reach Loki directly, those of remote hosts over the bridge.
    mkMonitoring =
      {
        host,
        lokiAddress ? (
          if host == "aerialis" then monitoring.loki.containerAddress else monitoring.bridge.address
        ),
        units ? [ ],
        exporters ? [ ],
        extraPrometheus ? { },
        hostInfo ? false,
      }:
      {
        monitoring = {
          enable = true;
          prometheus = recursiveUpdate (genAttrs ([ "nodeExporter" ] ++ exporters) (_: {
            enable = true;
          })) extraPrometheus;
          fluent-bit = {
            enable = true;
            inherit lokiAddress;
            lokiPort = monitoring.ports.loki;
            extraSystemdUnits = units;
          };
        }
        // optionalAttrs hostInfo { hostInfo.enable = true; };
      };

    mkProxyVhost =
      {
        upstream,
        acmeHost ? "garudalinux.org",
        location ? "/",
        realIp ? true,
        prologue ? "",
        locationExtraConfig ? "",
        extraLocations ? { },
        serverAliases ? [ ],
      }:
      {
        addSSL = true;
        http3 = true;
        quic = true;
        useACMEHost = acmeHost;
        extraConfig =
          optionalString (prologue != "") (prologue + "\n")
          + concatStringsSep "\n" (
            optional realIp config.garuda-lib.setRealIpFromConfig
            ++ [ config.garuda-lib.nginxReverseProxySettings ]
          )
          + "\n";
        locations = {
          ${location} = {
            proxyPass = upstream;
          }
          // optionalAttrs (locationExtraConfig != "") { extraConfig = locationExtraConfig; };
        }
        // extraLocations;
      }
      // optionalAttrs (serverAliases != [ ]) { inherit serverAliases; };

    mkCatchAllVhost =
      {
        acmeHost ? "garudalinux.org",
      }:
      {
        addSSL = true;
        http3 = true;
        quic = true;
        useACMEHost = acmeHost;
        extraConfig = ''
          log_not_found off;
          return 404;
        '';
      };

    mkCloudflaredVhost =
      args: config.garuda-lib.allowOnlyCloudflared (mkProxyVhost (args // { realIp = false; }));

    mkZerotrustVhost =
      args: config.garuda-lib.allowOnlyCloudflareZerotrust (mkProxyVhost (args // { realIp = false; }));

    mkWebFront =
      {
        host,
        vhosts,
        cloudflared ? true,
      }:
      {
        garuda =
          recursiveUpdate
            (mkMonitoring {
              inherit host;
              units = optional cloudflared "cloudflared-tunnel-garuda-cloudflared-legacy.service" ++ [
                "nginx.service"
              ];
              exporters = [ "nginxExporter" ];
            })
            {
              monitoring.fluent-bit.nginxAccessLog = {
                enable = true;
                hostLabel = "web-front-${host}";
              };
            };
        systemd.services = optionalAttrs cloudflared {
          cloudflared-metrics-proxy = mkTunnel {
            bind = (monitoring.hostContainers host).web-front;
            listen = monitoring.ports.cloudflaredMetrics;
            target = "127.0.0.1:${toString monitoring.ports.cloudflaredMetrics}";
            after = [ "cloudflared-tunnel-garuda-cloudflared-legacy.service" ];
            wants = [ "cloudflared-tunnel-garuda-cloudflared-legacy.service" ];
            description = "Expose cloudflared metrics on the container address";
          };
        };
        networking.firewall.interfaces."eth0".allowedTCPPorts =
          optional cloudflared monitoring.ports.cloudflaredMetrics;
        services = {
          nginx = {
            enable = true;
            statusPage = true;
            virtualHosts = vhosts;
          };
        }
        // optionalAttrs cloudflared {
          garuda-cloudflared = {
            enable = true;
            ingress = config.garuda-lib.generateCloudflaredIngress vhosts;
            tunnel-credentials = config.sops.secrets."cloudflare/tunnels/${host}".path;
          };
        };
        sops.secrets = optionalAttrs cloudflared { "cloudflare/tunnels/${host}" = { }; };
      };

    # Untrusted CI containers: no default modules, no user flake config.
    mkUntrustedRunner =
      {
        host,
        user,
        home,
        key,
        units,
        runners,
      }:
      {
        garuda =
          mkMonitoring {
            inherit host units;
          }
          // {
            services.compose-runner = runners;
          };
        virtualisation.docker = {
          autoPrune.enable = true;
          autoPrune.flags = [ "-a" ];
        };
        services.openssh.enable = true;
        users = {
          allowNoPasswordLogin = true;
          mutableUsers = false;
          users.${user} = {
            inherit home;
            isNormalUser = true;
            openssh.authorizedKeys.keyFiles = [ key ];
          };
        };
        nix.settings.trusted-users = [ user ];
        security.sudo.extraRules = [
          {
            users = [ user ];
            commands = [
              {
                command = "ALL";
                options = [ "NOPASSWD" ];
              }
            ];
          }
        ];
        systemd.oomd = {
          enable = true;
          enableSystemSlice = true;
          enableUserSlices = true;
        };
      };
  };
in
{
  config.garuda-lib = helpers;
}
