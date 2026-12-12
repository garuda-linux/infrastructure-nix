{
  config,
  garuda-lib,
  lib,
  pkgs,
  sources,
  ...
}:
let
  cfg = config.services.garuda-nspawn;

  hasActiveQuotas =
    value:
    builtins.any (o: !builtins.isNull value."${o}") [
      "maxMemorySoft"
      "maxMemoryHard"
      "maxCpu"
      "cpuWeight"
      "ioWeight"
    ];

  linkDefaults =
    options: lib.mapAttrs (name: value: value // { default = cfg.defaults."${name}"; }) options;

  defaultableOptions = {
    maxMemorySoft = lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      default = null;
    };
    maxMemoryHard = lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      default = null;
    };
    maxCpu = lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      default = null;
    };
    cpuWeight = lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      default = null;
    };
    ioWeight = lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      default = null;
    };
    needsDocker = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
    needsKvm = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
    needsGpu = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Pass the DRM devices of the host (/dev/dri) into the container, for example for QEMU with virgl.";
    };
    needsLoopPartitions = lib.mkOption {
      type = lib.types.bool;
      default = false;
    };
    writableApiVfs = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Mount /proc and /sys without nspawn's read-only and masking overmounts
        (SYSTEMD_NSPAWN_API_VFS_WRITABLE=yes), unmount nspawn's boot_id and kmsg
        file mounts inside the container and mount a full writable sysfs at
        /run/userns-sysfs.
      '';
    };
    defaults = lib.mkOption {
      type = lib.types.bool;
      default = true;
    };
  };

  individualOptions = {
    config = lib.mkOption { };
    mountHome = lib.mkOption {
      type = lib.types.nullOr lib.types.bool;
      default = null;
    };
    extraOptions = lib.mkOption {
      type = lib.types.attrs;
      default = { };
    };
    ipAddress = lib.mkOption {
      type = lib.types.str;
    };
  };

  submoduleOptions.options = (linkDefaults defaultableOptions) // individualOptions;

  containerNetwork = "${config.networking.hostName}-containers";
  dockerContainers = lib.filterAttrs (_name: value: value.needsDocker) cfg.containers;
in
{
  options.services.garuda-nspawn = {
    bridgeInterface = lib.mkOption {
      type = lib.types.str;
    };
    containers = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule submoduleOptions);
      default = { };
    };
    hostInterface = lib.mkOption {
      type = lib.types.str;
    };
    hostIp = lib.mkOption {
      type = lib.types.str;
    };
    networkPrefix = lib.mkOption {
      type = lib.types.ints.between 1 32;
      default = 24;
    };
    dockerCache = lib.mkOption {
      type = lib.types.str;
    };
    logDir = lib.mkOption {
      type = lib.types.str;
      description = "Host directory for each container's /var/log, which would otherwise sit in the ephemeral root on the host's /run tmpfs.";
    };
    defaults = lib.mkOption {
      type = lib.types.submodule { options = defaultableOptions; };
    };
  };
  config = {
    containers = lib.mapAttrs (
      name: cont:
      lib.mkMerge [
        {
          additionalCapabilities = [ "all" ];
          allowedDevices =
            (lib.lists.optionals cont.needsDocker [
              {
                node = "/dev/fuse";
                modifier = "rwm";
              }
              {
                node = "/dev/mapper/control";
                modifier = "rwm";
              }
            ])
            ++ (lib.lists.optionals cont.needsKvm [
              {
                node = "/dev/kvm";
                modifier = "rwm";
              }
            ])
            ++ (lib.lists.optionals cont.needsGpu [
              {
                node = "char-drm";
                modifier = "rwm";
              }
            ])
            ++ (lib.lists.optionals cont.needsLoopPartitions [
              {
                node = "block-blkext";
                modifier = "rwm";
              }
            ])
            ++ (lib.lists.optionals cont.defaults [
              {
                node = "/dev/loop-control";
                modifier = "rw";
              }
              {
                node = "block-loop";
                modifier = "rw";
              }
            ]);
          autoStart = true;
          bindMounts = lib.mkMerge (
            [
              {
                "log" = {
                  hostPath = "${cfg.logDir}/${name}";
                  isReadOnly = false;
                  mountPoint = "/var/log";
                };
              }
            ]
            ++ (lib.lists.optional cont.defaults {
              "dev-loop0" = {
                hostPath = "/dev/loop0";
                mountPoint = "/dev/loop0";
              };
              "ssh_ed25519" = {
                hostPath = builtins.dirOf garuda-lib.sshkeys.ed25519;
                isReadOnly = true;
                mountPoint = "/etc/ssh.host/";
              };
            })
            ++ (lib.lists.optional (if builtins.isNull cont.mountHome then cont.defaults else cont.mountHome) {
              "home" = {
                hostPath = "/home";
                isReadOnly = false;
                mountPoint = "/home";
              };
            })
            ++ (lib.lists.optional cont.needsKvm {
              "dev-kvm" = {
                hostPath = "/dev/kvm";
                mountPoint = "/dev/kvm";
              };
            })
            ++ (lib.lists.optional cont.needsGpu {
              "dev-dri" = {
                hostPath = "/dev/dri";
                mountPoint = "/dev/dri";
              };
            })
            ++ (lib.lists.optional cont.needsDocker {
              "dev-fuse" = {
                hostPath = "/dev/fuse";
                mountPoint = "/dev/fuse";
              };
              "dockercache" = {
                hostPath = "${cfg.dockerCache}/${name}";
                isReadOnly = false;
                mountPoint = "/var/lib/docker";
              };
            })
          );
          config = lib.mkMerge (
            [ cont.config ]
            ++ [
              {
                # The host runs systemd-resolved, so the inherited
                # /etc/resolv.conf points at the 127.0.0.53 stub.
                # Without resolved in the container that stub is dead
                # and all DNS breaks. Resolve via the host's stub on the
                # container bridge address instead.
                config.services.resolved = {
                  enable = true;
                  settings.Resolve.DNS = [ cfg.hostIp ];
                  settings.Resolve.Domains = [ garuda-lib.monitoring.tailnetDomain ];
                  settings.Resolve.FallbackDNS = [
                    "1.1.1.1"
                    "1.0.0.1"
                  ];
                };
                config.networking.useHostResolvConf = false;

                config.garuda.motd.parentHost = config.networking.hostName;

                # Container names repeat across hosts (web-front), so prefix the node ids
                config.topology.id = "${config.networking.hostName}-${name}";
                config.topology.self.name = name;

                # nix-topology doesn't know about hostBridge veths
                config.topology.self.interfaces.eth0 = {
                  network = containerNetwork;
                  physicalConnections = [
                    {
                      node = config.topology.id;
                      interface = cfg.bridgeInterface;
                      renderer.reverse = true;
                    }
                  ];
                };
              }
            ]
            ++ lib.lists.optional cont.writableApiVfs {
              # The kernel only allows a fresh /proc or sysfs in a nested user namespace if a fully
              # visible one exists. nspawn always bind-mounts files over /proc (boot_id, kmsg), so
              # remove them.
              config.systemd.services.nspawn-userns-apivfs = {
                description = "Make /proc and sysfs fully visible for nested user namespaces";
                wantedBy = [
                  "multi-user.target"
                  "docker.service"
                ];
                before = [ "docker.service" ];
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                };
                script = ''
                  for p in /proc/kmsg /proc/sys/kernel/random/boot_id; do
                    if ${pkgs.util-linux}/bin/mountpoint -q "$p"; then
                      ${pkgs.util-linux}/bin/umount "$p"
                    fi
                  done
                  mkdir -p /run/userns-sysfs
                  if ! ${pkgs.util-linux}/bin/mountpoint -q /run/userns-sysfs; then
                    ${pkgs.util-linux}/bin/mount -t sysfs -o nosuid,nodev,noexec sysfs /run/userns-sysfs
                  fi
                '';
              };
            }
            ++ lib.lists.optional cont.defaults {
              config.garuda-lib.minimalContainer = true;
              config.garuda-lib.sshkeys = {
                ed25519 = "/etc/ssh.host/ssh_host_ed25519_key";
                rsa = "/etc/ssh.host/ssh_host_rsa_key";
              };
            }
            ++ lib.lists.optional (garuda-lib.unifiedUID && cont.defaults) {
              config.garuda-lib.unifiedUID = true;
            }
          );
          ephemeral = true;
          hostAddress = cfg.hostIp;
          hostBridge = cfg.bridgeInterface;
          localAddress = "${cont.ipAddress}/${builtins.toString cfg.networkPrefix}";
          privateNetwork = true;
          timeoutStartSec = "10m";
          inherit (sources) specialArgs;
        }
        cont.extraOptions
      ]
    ) cfg.containers;

    environment.etc = lib.mkMerge [
      (lib.mapAttrs' (
        name: _value:
        lib.nameValuePair "systemd/nspawn/${name}.nspawn" {
          text = ''
            [Exec]
            SystemCallFilter=add_key keyctl bpf
          '';
        }
      ) dockerContainers)
      (lib.mapAttrs'
        # Keeps one container from hogging all host resources.
        (
          name: _value:
          lib.nameValuePair "systemd/system.control/container@${name}.service.d/quotas.conf" {
            text = ''
              [Service]
              ${lib.optionalString (!builtins.isNull _value.maxCpu || !builtins.isNull _value.cpuWeight) ''
                CPUAccounting=true
                ${lib.optionalString (!builtins.isNull _value.maxCpu) ''
                  CPUQuota=${toString (_value.maxCpu * 100)}.00%
                ''}
                ${lib.optionalString (!builtins.isNull _value.cpuWeight) ''
                  CPUWeight=${toString _value.cpuWeight}
                ''}
              ''}
              ${lib.optionalString
                (!builtins.isNull _value.maxMemorySoft || !builtins.isNull _value.maxMemoryHard)
                ''
                  MemoryAccounting=true
                  ${lib.optionalString (!builtins.isNull _value.maxMemorySoft) ''
                    MemoryHigh=${toString _value.maxMemorySoft}
                  ''}
                  ${lib.optionalString (!builtins.isNull _value.maxMemoryHard) ''
                    MemoryMax=${toString _value.maxMemoryHard}
                  ''}
                ''
              }
              ${lib.optionalString (!builtins.isNull _value.ioWeight) ''
                IOAccounting=true
                IOWeight=${toString _value.ioWeight}
              ''}
            '';
          }
        )
        (lib.filterAttrs (_name: hasActiveQuotas) cfg.containers)
      )
    ];

    systemd.services = lib.mapAttrs' (
      name: _value:
      lib.nameValuePair "container@${name}" {
        environment.SYSTEMD_NSPAWN_API_VFS_WRITABLE = "yes";
      }
    ) (lib.filterAttrs (_name: value: value.writableApiVfs) cfg.containers);

    systemd.tmpfiles.rules =
      lib.mapAttrsToList (name: _value: "d ${cfg.dockerCache}/${name} 1555 root root") dockerContainers
      ++ lib.mapAttrsToList (name: _value: "d ${cfg.logDir}/${name} 0755 root root") cfg.containers;

    # nspawn fails on missing bind sources. Own late file, so the explicit rules above win on overlap.
    systemd.tmpfiles.settings."zz-nspawn-bind-sources" =
      lib.genAttrs
        (lib.filter (path: path != null && !lib.hasPrefix "/dev/" path && !lib.hasPrefix "/run/" path) (
          lib.concatMap (container: map (mount: mount.hostPath) (lib.attrValues container.bindMounts)) (
            lib.attrValues config.containers
          )
        ))
        (_: {
          d = { };
        });

    topology = lib.mkIf (cfg.containers != { }) {
      networks.${containerNetwork} = {
        name = "${config.networking.hostName} containers";
        cidrv4 = "${cfg.hostIp}/${toString cfg.networkPrefix}";
      };
      self.interfaces.${cfg.bridgeInterface} = {
        network = containerNetwork;
        virtual = true;
      };
    };

    networking = lib.mkIf (cfg.containers != { }) {
      bridges."${cfg.bridgeInterface}" = {
        interfaces = [ ];
      };
      firewall.interfaces."${cfg.bridgeInterface}" = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [ 53 ];
      };
      interfaces."${cfg.bridgeInterface}".ipv4.addresses = [
        {
          address = cfg.hostIp;
          prefixLength = cfg.networkPrefix;
        }
      ];
      nat = {
        enable = true;
        enableIPv6 = false;
        externalInterface = cfg.hostInterface;
        internalInterfaces = [ cfg.bridgeInterface ];
        extraCommands = lib.optionalString config.services.tailscale.enable ''
          iptables -w -t nat -A nixos-nat-post -s ${cfg.hostIp}/${toString cfg.networkPrefix} -o ${config.services.tailscale.interfaceName} -j MASQUERADE
        '';
      };
    };

    # Expose the host's systemd-resolved stub on the bridge address so
    # containers can use it for DNS + MagicDNS. Inert on hosts without
    # resolved enabled.
    services.resolved.settings.Resolve.DNSStubListenerExtra = lib.mkIf (cfg.containers != { }) [
      cfg.hostIp
    ];
  };
}
