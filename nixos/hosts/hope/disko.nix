{ lib, pkgs, ... }:
let
  mountOptions = [
    "noatime"
    "compress=zstd:1"
  ];

  esp = label: mountpoint: {
    size = "1G";
    type = "EF00";
    content = {
      type = "filesystem";
      format = "vfat";
      extraArgs = [
        "-n"
        label
      ];
      inherit mountpoint;
      mountOptions = [ "umask=0077" ];
    };
  };
in
{
  disko.devices.disk = {
    a = {
      type = "disk";
      device = "/dev/nvme0n1";
      content = {
        type = "gpt";
        partitions = {
          esp = esp "NIXBOOT" "/boot";
          data.size = "100%";
        };
      };
    };
    b = {
      type = "disk";
      device = "/dev/nvme1n1";
      content = {
        type = "gpt";
        partitions = {
          esp = esp "NIXBOOT2" "/boot-fallback";
          data = {
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = [
                "-f"
                "-L"
                "NIXROOT"
                "-d"
                "raid1"
                "-m"
                "raid1"
                "/dev/disk/by-partlabel/disk-a-data"
              ];
              subvolumes = {
                "@data" = {
                  mountpoint = "/data";
                  inherit mountOptions;
                };
                "@nix" = {
                  mountpoint = "/nix";
                  inherit mountOptions;
                };
              };
            };
          };
        };
      };
    };
  };

  # Keeps the second disk bootable when the first one fails
  boot.loader.systemd-boot.extraInstallCommands = ''
    ${lib.getExe pkgs.rsync} -a --delete /boot/ /boot-fallback/
  '';
}
