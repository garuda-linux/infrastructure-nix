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
        # image-builder hands its outputs from the build to the publish jobs through /cache
        dockerCacheVolume = "/srv/gitlab-runner/cache:/cache";
      };

      hope-chaotic = {
        authenticationTokenConfigFile = config.sops.secrets."gitlab-runner/runners/hope-chaotic".path;
      };
    };
    volumeCleanup.enable = true;
  };

  sops.secrets = garuda-lib.mkSecrets [
    "gitlab-runner/runners/hope-nix-caching"
    "gitlab-runner/runners/hope-nix-privileged"
    "gitlab-runner/runners/hope-chaotic"
  ];

  system.stateVersion = "26.11";
}
