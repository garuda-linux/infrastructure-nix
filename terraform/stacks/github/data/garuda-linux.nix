{ helpers, ... }:
let
  # Mirrors of GitLab projects, merged there and never on GitHub.
  mirror = {
    allow_rebase_merge = false;
    allow_squash_merge = false;
  };
in
{
  github.orgs.garuda-linux = {
    settings = {
      advanced_security_enabled_for_new_repositories = false;
      billing_email = "team@garudalinux.org";
      blog = "https://garudalinux.org";
      default_repository_permission = "read";
      dependabot_alerts_enabled_for_new_repositories = true;
      dependabot_security_updates_enabled_for_new_repositories = true;
      dependency_graph_enabled_for_new_repositories = true;
      description = "A beautiful Arch based Linux distribution";
      email = "team@garudalinux.org";
      has_organization_projects = true;
      has_repository_projects = true;
      members_can_create_internal_repositories = false;
      members_can_create_pages = true;
      members_can_create_private_pages = true;
      members_can_create_private_repositories = true;
      members_can_create_public_pages = true;
      members_can_create_public_repositories = true;
      members_can_create_repositories = true;
      members_can_fork_private_repositories = false;
      name = "Garuda Linux";
      secret_scanning_enabled_for_new_repositories = true;
      secret_scanning_push_protection_enabled_for_new_repositories = false;
      web_commit_signoff_required = false;
    };
    members = helpers.roles {
      admin = [
        "JustTNE"
        "dr460nf1r3"
        "sgse"
      ];
      member = [
        "Edu4rdSHL"
        "FGD-Garuda"
        "Technetium1"
        "Vo1dSh4d0w"
        "a0xz"
        "stefanwimmer128"
      ];
    };
    teams = {
      firedragon = {
        description = "FireDragon maintainers";
        name = "FireDragon";
        members = helpers.roles {
          maintainer = [ "dr460nf1r3" ];
          member = [
            "FGD-Garuda"
            "stefanwimmer128"
          ];
        };
        repositories = helpers.grants { maintain = [ "firedragon" ]; };
      };
      ops = {
        description = "Operations team for Garuda Linux";
        name = "ops";
        members = helpers.roles {
          maintainer = [
            "JustTNE"
            "dr460nf1r3"
            "sgse"
          ];
        };
        repositories = helpers.grants { pull = [ "firedragon" ]; };
      };
      web = {
        description = "Web stuff";
        name = "web";
        members = helpers.roles {
          maintainer = [ "dr460nf1r3" ];
          member = [ "Vo1dSh4d0w" ];
        };
        repositories = helpers.grants { pull = [ "firedragon" ]; };
      };
    };
    repositories = {
      btrfs-assistant = {
        archived = true;
        description = "An application for managing BTRFS subvolumes and Snapper snapshots (mirrored from GitLab)";
        has_projects = true;
        has_wiki = true;
        homepage_url = "https://gitlab.com/garuda-linux/applications/btrfs-assistant";
        topics = [
          "btrfs-snapshots"
          "btrfs"
          "snapper"
        ];
      };
      firedragon = mirror // {
        description = "FireDragon is a cross-platform, feature-rich and privacy-focused web browser (mirrored from GitLab)";
        homepage_url = "https://firedragon.garudalinux.org";
        topics = [
          "firedragon"
          "firefox"
          "privacy"
          "browser"
          "garuda-linux"
        ];
        branch_protections = {
          Firedragon = {
            allows_deletions = false;
            allows_force_pushes = true;
            enforce_admins = false;
            lock_branch = false;
            require_conversation_resolution = false;
            require_signed_commits = false;
            required_linear_history = false;
          };
        };
      };
      garuda-downloader = {
        archived = true;
        default_branch = "master";
        description = "Zsync2 enabled Garuda Linux iso downloader (mirrored from GitLab)";
        has_projects = true;
        has_wiki = true;
        homepage_url = "https://gitlab.com/garuda-linux/applications/garuda-downloader";
        topics = [
          "garudalinux"
          "downloader"
          "zsync"
        ];
      };
      garuda-ng = {
        allow_update_branch = true;
        delete_branch_on_merge = true;
        description = "Component library for the website-based projects of Garuda Linux 🦅";
        homepage_url = "https://garuda-ng.pages.dev";
        merge_commit_message = "BLANK";
        merge_commit_title = "PR_TITLE";
        topics = [
          "angular"
          "component-library"
          "garuda-linux"
          "primeng"
        ];
      };
      garuda-nix = mirror // {
        description = "Garuda Nix - a flake enabling dual-boot, same-partition Garuda/NixOS installations, as well as a ready-made ISO installer for NixOS ❄️🦅 (mirrored from GitLab)";
        has_issues = false;
        homepage_url = "https://nix.garudalinux.org";
        topics = [
          "garuda-linux"
          "nixos-flake"
          "subsystem"
        ];
      };
      garuda-system-maintenance = mirror // {
        default_branch = "master";
        description = "Maintenance utility which helps with system tasks (mirrored from GitLab)";
        homepage_url = "https://gitlab.com/garuda-linux/applications/garuda-system-maintenance";
        topics = [
          "system-maintenance"
          "garudalinux"
        ];
      };
      garuda-tools = mirror // {
        default_branch = "deployiso";
        description = "Tools required to build Garuda images (mirrored from GitLab)";
        homepage_url = "https://gitlab.com/garuda-linux/tools/garuda-tools";
        topics = [
          "garudalinux"
          "tools"
          "iso"
        ];
      };
      home-manager = {
        archived = true;
        default_branch = "master";
        description = "Manage a user environment using Nix  [maintainer=@rycee] ";
        has_issues = false;
        has_projects = true;
        has_wiki = true;
        homepage_url = "https://nix-community.github.io/home-manager/";
      };
      image-builder = mirror // {
        description = "Mkosi-based setup for building Garuda ISO, qcow, OCI images and more 📀 (mirrored from GitLab))";
        homepage_url = "https://garudalinux.org";
        topics = [
          "garuda-linux"
          "image"
          "iso"
          "mkosi"
          "oci-image"
        ];
      };
      infrastructure = {
        archived = true;
        description = "Holds Ansible & docker-compose configurations of the infrastructure 🖥 (DEPRECATED)";
        has_projects = true;
        has_wiki = true;
        homepage_url = "";
        topics = [
          "ansible"
          "docker-compose"
          "garuda-linux"
        ];
      };
      infrastructure-nix = mirror // {
        description = "Our new NixOS infrastructure flake 👩🏻‍💻 (pull/push mirror with GitLab)";
        homepage_url = "https://docs.garudalinux.net";
        topics = [
          "garuda-linux"
          "infrastructure"
          "nixos"
        ];
      };
      pkgbuilds = mirror // {
        description = "This repo contains all of Garuda Linux' own PKGBUILDs 📜 (mirrored from GitLab) ";
        homepage_url = "https://gitlab.com/garuda-linux/pkgbuilds";
        topics = [
          "garuda-linux"
          "gitlab-mirror"
          "pkgbuild"
        ];
      };
      pkgbuilds-aur = {
        archived = true;
        description = "This is an upcoming repository that provides a curated list of AUR packages 👾";
        homepage_url = "https://gitlab.com/garuda-linux/pkgsbuilds-aur";
        topics = [
          "aur"
          "garuda-linux"
          "pkgbuilds"
        ];
      };
      startpage-v2 = mirror // {
        description = "New Garuda Linux general purpose startpage, built with Angular in Catppuccin style 🐈 (mirrored from GitLab)";
        homepage_url = "https://start.garudalinux.org";
        topics = [
          "angular"
          "garuda-linux"
          "startpage"
          "catppuccin"
        ];
      };
      toolbox = mirror // {
        description = "One-stop solution for managing Garuda Linux systems.";
        homepage_url = "https://garudalinux.org";
        topics = [
          "angular"
          "electron"
          "garuda-linux"
        ];
      };
    };
  };
}
