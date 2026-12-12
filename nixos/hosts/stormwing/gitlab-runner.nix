{
  garuda-lib,
  sources,
  ...
}:
{
  imports = sources.defaultModules ++ [ ../../modules ];

  garuda = garuda-lib.mkMonitoring {
    host = "stormwing";
    units = [
      "docker.service"
      "gitlab-runner.service"
    ];
  };

  services.garuda-gitlab-runner = {
    enable = true;
    runners = {
      # A FireDragon build takes one to two hours.
      stormwing-firedragon.limit = 1;
      stormwing-firedragon-dind.dind.enable = true;
    };
    volumeCleanup.enable = true;
  };

  system.stateVersion = "26.11";
}
