{
  config,
  lib,
  ...
}:
{
  systemd.services.create-homedirs = lib.mkIf (!config.boot.isContainer) {
    enable = true;
    wantedBy = [ "multi-user.target" ];
    before = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      set -e
      function create_home_if_missing {
          if [ -d "$1" ]; then
              echo "Home directory for $2 already exists"
          else
              install -d -m 0700 -o "$2" -g "$3" "$1"
              echo "Created home directory for $2"
          fi
      }
      ${lib.strings.concatLines (
        lib.mapAttrsToList (name: user: ''
          create_home_if_missing "${user.home}" "${name}" "${user.group}"
        '') (lib.attrsets.filterAttrs (_name: user: user.isNormalUser) config.users.users)
      )}
    '';
  };
}
