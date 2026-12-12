{
  gitlab.runners = {
    hope-nix-caching = {
      host = "hope";
      group = "garuda-linux";
      tags = [ "nix" ];
      untagged = true;
    };

    hope-nix-privileged = {
      host = "hope";
      group = "garuda-linux";
      tags = [ "nix-privileged" ];
      protected = true;
    };

    stormwing-firedragon = {
      host = "stormwing";
      group = "garuda-linux/firedragon";
      tags = [
        "firedragon"
        "build"
      ];
    };

    # make-image in FireDragon needs `services: [docker:dind]`, there is no host Docker socket in the job.
    stormwing-firedragon-dind = {
      host = "stormwing";
      group = "garuda-linux/firedragon";
      tags = [
        "firedragon"
        "dind"
      ];
      protected = true;
    };
  };
}
