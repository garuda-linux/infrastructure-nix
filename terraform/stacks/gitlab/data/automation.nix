let
  scheduled = [
    "garuda-linux/applications/linux-garuda"
    "garuda-linux/changelogs"
    "garuda-linux/garuda-nix"
    "garuda-linux/pkgbuilds"
    "garuda-linux/tools/chaotic-manager"
    "garuda-linux/tools/garuda-distrobox"
    "garuda-linux/tools/gitlab-ci-commons"
    "garuda-linux/tools/image-builder"
    "garuda-linux/tools/renovate-runner"
  ];

  schedule = active: cron: cron_timezone: ref: {
    inherit
      active
      cron
      cron_timezone
      ref
      ;
  };

  withInputs =
    inputs: s:
    s
    // {
      inputs = builtins.attrValues (builtins.mapAttrs (name: value: { inherit name value; }) inputs);
    };

  runSchedule =
    trigger:
    withInputs {
      operation = "Run Schedule";
      inherit trigger;
    };

  main = "refs/heads/main";
  berlin = "Europe/Berlin";
  vienna = "Europe/Vienna";

  public = value: {
    inherit value;
    masked = false;
  };

  fromSops = attrs: { secret = true; } // attrs;

  # SSH keys cannot be masked.
  sshKey = fromSops {
    masked = false;
    raw = false;
  };

  tag.create_access_level = "maintainer";
  writeRepository = [ "write_repository" ];
  apiWrite = [
    "api"
    "write_repository"
  ];
in
{
  # Service accounts get project access through teams like people, because the membership lock blocks direct project
  # members.
  gitlab.teams = {
    "garuda-linux/teams/ci" = {
      name = "CI";
      description = "CI service account, pushes commits, tags and releases from pipelines.";
      service_accounts = [ "garuda-linux-ci" ];
      projects = {
        "garuda-linux/applications/linux-garuda" = "maintainer";
        "garuda-linux/changelogs" = "developer";
        "garuda-linux/firedragon/documentation" = "maintainer";
        "garuda-linux/garuda-nix" = "maintainer";
        "garuda-linux/pkgbuilds" = "maintainer";
        "garuda-linux/tools/chaotic-manager" = "maintainer";
      };
    };

    # Maintainer, because the schedules run on protected branches.
    "garuda-linux/teams/scheduler" = {
      name = "Scheduler";
      description = "Scheduler service account, owns the pipeline schedules.";
      service_accounts = [ "garuda-linux-scheduler" ];
      projects = builtins.listToAttrs (
        map (path: {
          name = path;
          value = "maintainer";
        }) scheduled
      );
    };
  };

  gitlab.service_accounts = {
    garuda-linux-ci = {
      name = "Garuda Linux CI";
      email = "ci@garudalinux.org";
      tokens = {
        linux-garuda.scopes = apiWrite;
        changelogs.scopes = writeRepository;
        firedragon-documentation.scopes = [
          "read_repository"
          "write_repository"
        ];
        garuda-nix.scopes = apiWrite;
        pkgbuilds.scopes = apiWrite;
        chaotic-manager.scopes = writeRepository;
      };
    };
    garuda-linux-renovate = {
      name = "Renovate";
      groups.garuda-linux = "maintainer";
      tokens.renovate = {
        description = "Renovate Runner";
        scopes = [
          "api"
          "read_api"
          "read_repository"
          "write_repository"
        ];
      };
    };
    garuda-linux-scheduler = {
      name = "Scheduler";
      tokens.terraform = {
        description = "Terraform creates the pipeline schedules with it";
        scopes = [ "api" ];
      };
    };
  };
  gitlab.scheduler = "garuda-linux-scheduler/terraform";

  gitlab.projects = {
    "garuda-linux/applications/linux-garuda" = {
      variables =
        let
          ci = {
            token = "garuda-linux-ci/linux-garuda";
            hidden = true;
          };
        in
        {
          ACCESS_TOKEN = ci;
          # For glab release create, which reads GITLAB_TOKEN.
          GITLAB_TOKEN = ci;
        };
      schedules.Update = schedule true "23 21 * * *" berlin main;
    };
    "garuda-linux/changelogs" = {
      variables.CI_GIT_TOKEN.token = "garuda-linux-ci/changelogs";
      schedules."Update Upcoming.md" = schedule true "10 0 * * 4" berlin "refs/heads/master";
    };
    "garuda-linux/firedragon/documentation" = {
      variables.ACCESS_TOKEN = {
        token = "garuda-linux-ci/firedragon-documentation";
        raw = false;
        description = "Push to cf-pages";
      };
    };
    "garuda-linux/firedragon/firedragon13" = {
      protected_tags."v*" = tag;
      variables.BUILDX_NO_DEFAULT_ATTESTATIONS = public "1" // {
        protected = false;
        description = "https://forum.gitlab.com/t/started-yesterday-docker-push-error-from-registry-blob-unknown-to-registry/134733/3";
      };
    };
    "garuda-linux/garuda-nix" = {
      variables = {
        ACCESS_TOKEN = {
          token = "garuda-linux-ci/garuda-nix";
          raw = false;
        };
        GITLAB_TOKEN = {
          token = "garuda-linux-ci/garuda-nix";
          hidden = true;
        };
        DEPLOY_PORT = public "210";
        DEPLOY_HOST = fromSops { };
        DEPLOY_USER = fromSops { };
        DEPLOY_PATH = fromSops { };
        DEPLOY_KEY = fromSops {
          protected = false;
          masked = false;
          variable_type = "file";
        };
      };
      schedules."Daily flake update" = schedule true "0 6 * * *" vienna main;
    };
    "garuda-linux/pkgbuilds" = {
      variables = {
        ACCESS_TOKEN = {
          token = "garuda-linux-ci/pkgbuilds";
          hidden = true;
          description = "Access token labeled CI";
        };
        DEPLOY_KEY = sshKey;
        AUR_KEY = sshKey;
        REDIS_PASSWORD = fromSops { raw = false; };
        GITHUB_TOKEN = fromSops {
          hidden = true;
          description = "call the builders";
        };
      };
      schedules = {
        "Update packages" = runSchedule "" (schedule true "*/30 * * * *" berlin main);
        "Daily rebuilds" = runSchedule "daily" (schedule true "39 20 * * *" vienna main);
      };
    };
    "garuda-linux/tools/chaotic-manager" = {
      variables.ACCESS_TOKEN = {
        token = "garuda-linux-ci/chaotic-manager";
        raw = false;
        description = "CI token";
      };
      schedules."Update archlinux based build container" = schedule true "39 7 * * *" berlin main;
    };
    "garuda-linux/tools/garuda-distrobox".schedules."Update Docker image" =
      schedule false "18 6 * * *" berlin
        main;
    "garuda-linux/tools/gitlab-ci-commons".schedules."Update containers" =
      schedule true "50 17 * * 5" vienna
        main;
    "garuda-linux/tools/image-builder" = {
      protected_tags."*" = tag;
      # The Secure Boot keys SB_* stay unmanaged.
      variables = {
        OPENQA_HOST = public "https://openqa.garudalinux.org";
        OPENQA_DISTRI_URL = public "https://gitlab.com/garuda-linux/tools/os-autoinst-distri-garuda.git";
        OPENQA_DISTRI_REF = public "main";
        OPENQA_API_KEY = fromSops { };
        OPENQA_API_SECRET = fromSops { };
        OPENQA_TS_AUTHKEY = fromSops { };
        TELEGRAM_BOT_TOKEN = fromSops { };
        TELEGRAM_CHAT_ID = fromSops { };
      };
      schedules = {
        "openQA update" = withInputs { only_openqa_image = "true"; } (
          schedule true "8 17 * * 0" berlin main
        );
        "UKI update" = withInputs { only_uki = "true"; } (schedule true "17 * * * *" berlin main);
      };
    };
    "garuda-linux/tools/iso-profiles" = {
      variables.DEPLOY_KEY = sshKey // {
        protected = false;
      };
    };
    "garuda-linux/tools/renovate-runner" = {
      variables = {
        RENOVATE_TOKEN.token = "garuda-linux-renovate/renovate";
        RENOVATE_GITHUB_COM_TOKEN = fromSops { raw = false; };
        # Renovate splits a value that is not JSON5 at commas
        RENOVATE_ALLOWED_COMMANDS = public (
          builtins.concatStringsSep "," [
            "^bash packages/update-hashes\\.sh$"
            "^bash ci/renovate-hashes\\.sh (shim|nix-direnv|arch-snapshot)$"
            "^\\./scripts/update-website-hashes\\.sh$"
          ]
        );
        RENOVATE_EXTRA_FLAGS =
          public "--autodiscover=true --autodiscover-filter=!garuda-linux/tools/garuda-ng --onboarding=false"
          // {
            raw = false;
          };
      };
      schedules."Renovate Schedule" = schedule true "58 5 * * *" berlin main;
    };
  };
}
