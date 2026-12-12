{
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

  services.garuda-gitlab-runner = {
    enable = true;
    runners = {
      hope-nix-caching.nix-caching.enable = true;

      # Privileged and root (no userns remap), with /dev/kvm, so protected in data/runners.nix.
      hope-nix-privileged = {
        nix-privileged.enable = true;
        kvm.enable = true;
        # The ISO jobs of image-builder write to /data/iso/image-builder on the host
        dockerExtraVolumes = [ "/srv/iso/image-builder:/publish/iso" ];
        # image-builder hands its outputs from the build to the publish jobs through /cache
        dockerCacheVolume = "/srv/gitlab-runner/cache:/cache";
      };

      hope-chaotic = { };
    };
    volumeCleanup.enable = true;
  };

  system.stateVersion = "26.11";
}
