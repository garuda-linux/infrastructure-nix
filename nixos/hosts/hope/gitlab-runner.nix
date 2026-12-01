{
  config,
  garuda-lib,
  sources,
  ...
}:
{
  imports = sources.defaultModules ++ [ ../../modules ];

  garuda = garuda-lib.mkMonitoring {
    host = "hope";
    units = [
      "docker.service"
      "gitlab-runner.service"
    ];
  };

  networking.firewall.interfaces."eth0".allowedTCPPorts = [ 9252 ];

  services.garuda-gitlab-runner = {
    enable = true;
    runners = {
      hope-nix-caching = {
        authenticationTokenConfigFile = config.sops.secrets."gitlab-runner/runners/hope-nix-caching".path;
        nix-caching.enable = true;
      };

      # Privileged and root (no userns remap), with /dev/kvm.
      # Set to "protected" in GitLab, so only main branch jobs reach it.
      hope-nix-privileged = {
        authenticationTokenConfigFile =
          config.sops.secrets."gitlab-runner/runners/hope-nix-privileged".path;
        nix-privileged.enable = true;
        kvm.enable = true;
        # The ISO jobs of image-builder write to /data/iso/image-builder on the host
        dockerExtraVolumes = [ "/srv/iso/image-builder:/publish/iso" ];
      };
    };
    volumeCleanup.enable = true;
  };

  sops.secrets = garuda-lib.mkSecrets [
    "gitlab-runner/runners/hope-nix-caching"
    "gitlab-runner/runners/hope-nix-privileged"
  ];

  system.stateVersion = "26.11";
}
