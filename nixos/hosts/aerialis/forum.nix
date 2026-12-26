{
  config,
  garuda-lib,
  pkgs,
  sources,
  ...
}:
{
  imports = sources.defaultModules ++ [ ../../modules ];

  garuda = garuda-lib.mkMonitoring {
    host = "aerialis";
    units = [ "docker.service" ];
  };

  # Enable Docker since we use the official Docker image in /var/discourse
  virtualisation.docker.enable = true;

  systemd.services.discourse-db-dump = {
    description = "Dump the Discourse database";
    after = [ "docker.service" ];
    requires = [ "docker.service" ];
    path = [
      config.virtualisation.docker.package
      pkgs.gzip
    ];
    script = ''
      set -o pipefail
      umask 0077
      mkdir -p /var/discourse/backup
      cd /var/discourse/backup
      docker exec -u postgres app pg_dump discourse | gzip --rsyncable > discourse.sql.gz.tmp
      mv discourse.sql.gz.tmp discourse.sql.gz
    '';
    serviceConfig.Type = "oneshot";
    startAt = "*-*-* 23:30:00";
  };

  topology.self.services.discourse = {
    name = "Discourse";
    icon = "${(pkgs.callPackage ../../topology-icons.nix { }).discourse}";
    info = "https://forum.garudalinux.org";
  };

  # Open required port
  networking.firewall.allowedTCPPorts = [ 80 ];

  system.stateVersion = "25.05";
}
