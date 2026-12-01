{ config, lib, ... }:
let
  inherit (config.garuda.newgen) dataDir;
  persistentDir = "${dataDir}/persistent";
in
{
  options.garuda.newgen.dataDir = lib.mkOption {
    type = lib.types.str;
    default = "/data_1";
    description = "Filesystem that holds /nix and the persistent state.";
  };

  config = {
    # We want to have same UID's in all containers to allow sharing home directories
    garuda-lib.unifiedUID = true;

    fileSystems."/" = {
      device = "none";
      fsType = "tmpfs";
      options = [
        "defaults"
        "size=50%"
        "mode=755"
      ];
    };

    # The disks behind dataDir, /nix and /boot come from newgen-disks.nix or a disko config
    fileSystems.${dataDir} = {
      neededForBoot = true;
      depends = [ "/" ];
    };

    services.openssh = {
      ports = [ 666 ];
      hostKeys = [
        {
          type = "ed25519";
          path = "${persistentDir}/etc/ssh/ssh_host_ed25519_key";
        }
        {
          type = "rsa";
          bits = 4096;
          path = "${persistentDir}/etc/ssh/ssh_host_rsa_key";
        }
      ];
    };

    services.garuda-nspawn = {
      bridgeInterface = "br0";
      hostInterface = "eth0";
      hostIp = "10.0.5.1";
      defaults = {
        maxMemorySoft = 48318382080; # 45 GiB
        maxMemoryHard = 53687091200; # 50 GiB
        maxCpu = 18;
      };
    };

    # Hetzner vSwitch, its MTU is fixed at 1400
    networking.vlans.vswitch = {
      id = config.garuda-lib.vswitch.vlan;
      interface = "eth0";
    };
    networking.interfaces.vswitch = {
      mtu = 1400;
      ipv4.addresses = [
        {
          address = config.garuda-lib.vswitch.ips.${config.networking.hostName};
          prefixLength = 24;
        }
      ];
    };

    networking.firewall.trustedInterfaces = [
      "br0"
      "vswitch"
    ];

    garuda-lib.sshkeys = {
      ed25519 = "${persistentDir}/etc/ssh/ssh_host_ed25519_key";
      rsa = "${persistentDir}/etc/ssh/ssh_host_rsa_key";
    };

    environment.persistence.${persistentDir} = {
      enable = true;
      hideMounts = true;
      directories = [
        "/home"
        "/var/cache/netdata"
        "/var/cache/tailscale"
        "/var/lib/borgmatic"
        "/var/lib/netdata"
        "/var/lib/nixos"
        "/var/lib/tailscale"
        "/var/lib/vnstat"
        "/var/log"
      ];
      files = [
        "/etc/machine-id"
      ];
    };

    security.sudo.extraConfig = ''
      Defaults lecture = never
    '';
  };
}
