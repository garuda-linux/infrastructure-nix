{
  garuda-lib,
  pkgs,
  sources,
  config,
  lib,
  ...
}:
let
  server_config = pkgs.writeText "server-config" ''
    {
      "Servers": {
        "1": {
          "Name": "Main",
          "Group": "Garuda",
          "Username": "pgadmin",
          "Host": "/var/run/postgresql",
          "Port": 5432,
          "SSLMode": "prefer",
          "MaintenanceDB": "postgres",
          "PasswordExecCommand": "none",
          "Shared": true,
          "SharedUsername": "pgadmin"
        }
      }
    }
  '';
in
{
  imports = sources.defaultModules ++ [ ../../modules ];

  garuda = garuda-lib.mkMonitoring {
    host = "aerialis";
    units = [
      "firefox-syncserver.service"
      "postgresql.service"
    ];
  };

  services.postgresql = {
    enable = true;
    ensureDatabases = [
      "chaotic-aur"
      "chaotic-nyx"
      "mastodon"
      "openqa"
      "roundcube"
    ];
    ensureUsers = [
      {
        name = "mastodon";
        ensureDBOwnership = true;
      }
      {
        name = "pgadmin";
        ensureClauses.superuser = true;
      }
      {
        name = "chaotic-router";
      }
      {
        name = "chaotic-aur";
        ensureDBOwnership = true;
      }
      {
        name = "chaotic-nyx";
        ensureDBOwnership = true;
      }
      {
        name = "netdata";
        ensureClauses.login = true;
      }
      {
        name = "openqa";
        ensureDBOwnership = true;
      }
      {
        name = "roundcube";
        ensureDBOwnership = true;
      }
    ];
    extensions = with pkgs.postgresql_18.pkgs; [
      pg_hll # chaotic-aur uses this for the useragent/ip statistics
      pg_repack # this lets us run the vacuum online
    ];
    authentication = lib.mkForce ''
      local all all peer
      hostssl chaotic-aur chaotic-router 0.0.0.0/0 scram-sha-256
      hostssl chaotic-nyx chaotic-nyx 0.0.0.0/0 scram-sha-256
      host all netdata 10.0.5.1/32 scram-sha-256
      # Reject anything else coming from the outside world somehow someway
      host all all 10.0.5.1/32 reject
      # Allow connections from the internal network
      host all all 10.0.5.0/24 scram-sha-256
      # Allow localhost connections
      host all all 127.0.0.1/32 scram-sha-256
      # Block the rest of the internet
      host all all 0.0.0.0/0 reject
    '';
    # This is publically accessible now through port 5432, however only the chaotic-router and chaotic-nyx
    # users can access their databases through the internet, and only over TLS
    enableTCPIP = true;
    package = pkgs.postgresql_18;
    settings = {
      ssl = true;
      ssl_cert_file = "${config.services.postgresql.dataDir}/server.crt";
      ssl_key_file = "${config.services.postgresql.dataDir}/server.key";

      # Defaults (128MB / 4GB) are far too small for a cluster shared by multiple services
      shared_buffers = "4GB";
      effective_cache_size = "12GB";
    };
  };

  # Lives here to reach the database over the local socket with peer authentication
  services.firefox-syncserver = {
    enable = true;
    database.type = "postgresql";
    secrets = config.sops.templates."syncserver.env".path;
    settings.host = "0.0.0.0";
    singleNode = {
      enable = true;
      hostname = "ffsync.garudalinux.org";
      url = "https://ffsync.garudalinux.org";
      capacity = 100000;
    };
  };

  # Backups: borgmatic on the host dumps all databases with pg_dumpall (nixos/services/backup.nix)

  services.pgadmin = {
    enable = true;
    initialEmail = "team@garudalinux.org";
    initialPasswordFile = config.sops.secrets."postgres/pg_admin".path;
    openFirewall = true;
    settings = {
      DEFAULT_SERVER = "10.0.5.20";
      FIXED_BINARY_PATHS = {
        "pg" = "${config.services.postgresql.package}/bin";
      };
      SUPPORT_SSH_TUNNEL = false;
      AUTHENTICATION_SOURCES = [ "webserver" ];
      WEBSERVER_REMOTE_USER = "X-Forwarded-User";
      WEBSERVER_REMOTE_USER_FROM_HEADER = true;
      WEBSERVER_TRUSTED_PROXIES = [ garuda-lib.monitoring.aerialisContainers.web-front ];
      MASTER_PASSWORD_REQUIRED = false;
      SERVER_PASSEXEC_COMMANDS.none = [ "${pkgs.coreutils}/bin/true" ];
    };
  };

  systemd.services.pgadmin = {
    preStart = lib.mkAfter ''
      EMAIL=${lib.escapeShellArg config.services.pgadmin.initialEmail}
      FILE=${lib.escapeShellArg server_config}
      ${config.services.pgadmin.package}/bin/pgadmin4-cli load-servers "$FILE" --user "$EMAIL" --replace
    '';
  };

  # Serve the live ACME wildcard cert to Postgres for external TLS
  system.activationScripts.postgresServerCert = ''
    install -o postgres -g postgres -m 0600 \
      /var/lib/acme/garudalinux.org/key.pem \
      ${config.services.postgresql.dataDir}/server.key
    install -o postgres -g postgres -m 0644 \
      /var/lib/acme/garudalinux.org/fullchain.pem \
      ${config.services.postgresql.dataDir}/server.crt
  '';

  # Open up ports for Postgres and the Firefox syncserver
  networking.firewall.allowedTCPPorts = [
    5432
    config.services.firefox-syncserver.settings.port
  ];

  sops.secrets."postgres/pg_admin" = { };
  sops.secrets."postgres/netdata" = {
    owner = "postgres";
    group = "postgres";
    mode = "0400";
  };
  # Shared with the openqa container
  sops.secrets."openqa/db_password" = {
    owner = "postgres";
    group = "postgres";
    mode = "0400";
  };

  # Shared with the mail container
  sops.secrets."mail/roundcube_db_password" = {
    owner = "postgres";
    group = "postgres";
    mode = "0400";
  };

  sops.secrets."syncserver/master_secret" = { };
  sops.templates."syncserver.env" = {
    content = ''
      SYNC_MASTER_SECRET=${config.sops.placeholder."syncserver/master_secret"}
      SYNC_TOKENSERVER__FXA_METRICS_HASH_SECRET=${config.sops.placeholder."syncserver/master_secret"}
    '';
    restartUnits = [ "firefox-syncserver.service" ];
  };

  systemd.services.postgresql.postStart = lib.mkAfter ''
    PASS=$(cat ${config.sops.secrets."postgres/netdata".path})
    ${config.services.postgresql.package}/bin/psql -U postgres -c "ALTER USER netdata WITH LOGIN PASSWORD '$PASS'"
    ${config.services.postgresql.package}/bin/psql -U postgres -c "GRANT pg_monitor TO netdata"
  '';

  # ensureUsers runs here, after postStart
  systemd.services.postgresql-setup.script = lib.mkAfter ''
    PASS=$(cat ${config.sops.secrets."openqa/db_password".path})
    psql -d postgres -v ON_ERROR_STOP=1 -c "ALTER USER openqa WITH LOGIN PASSWORD '$PASS'"
    PASS=$(cat ${config.sops.secrets."mail/roundcube_db_password".path})
    psql -d postgres -v ON_ERROR_STOP=1 -c "ALTER USER roundcube WITH LOGIN PASSWORD '$PASS'"
  '';

  system.stateVersion = "23.05";
}
