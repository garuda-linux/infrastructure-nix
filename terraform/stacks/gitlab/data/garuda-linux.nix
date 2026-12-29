{ common, ... }:
let
  inherit (common)
    branch
    group
    members
    project
    ;

  firedragon = project // {
    allow_merge_on_skipped_pipeline = false;
    build_timeout = 7200;
    ci_config_path = "";
    default_branch = "main";
    suggestion_commit_message = "";
    topics = [
      "browser"
      "firedragon"
      "firefox"
      "garuda-linux"
      "privacy"
    ];
    protected_branches.main = branch { };
  };
in
{
  gitlab = {
    groups = {
      garuda-linux = group // {
        allow_merge_on_skipped_pipeline = false;
        description = "Garuda Linux is a feature-rich and easy to use Linux distribution.";
        mentions_disabled = false;
        name = "Garuda Linux 🦅";
        only_allow_merge_if_all_discussions_are_resolved = false;
        only_allow_merge_if_pipeline_succeeds = false;
        prevent_forking_outside_group = false;
        prevent_sharing_groups_outside_hierarchy = false;
        project_creation_level = "maintainer";
        subgroup_creation_level = "owner";
        inherit (project) push_rules;

        # Owners stay direct members, so a broken team share cannot lock everyone out.
        members = members {
          owner = [
            "JustTNE"
            "SGSm"
            "dal.delmonico"
            "dr460nf1r3"
          ];
        };
      };
      "garuda-linux/applications" = group // {
        description = "Applications made for Garuda Linux.";
        name = "Applications";
        parent = "garuda-linux";
      };
      "garuda-linux/firedragon" = group // {
        description = "The home of the FireDragon browser.";
        name = "FireDragon";
        parent = "garuda-linux";
      };
      "garuda-linux/themes-and-settings" = group // {
        description = "Theming and settings sources, as well as artwork.";
        name = "Themes and Settings";
        parent = "garuda-linux";
      };
      "garuda-linux/themes-and-settings/artwork" = group // {
        description = "Artwork for Garuda Linux.";
        name = "Artwork";
        parent = "garuda-linux/themes-and-settings";
      };
      "garuda-linux/themes-and-settings/settings" = group // {
        description = "Settings for Garuda Linux.";
        name = "Settings";
        parent = "garuda-linux/themes-and-settings";
      };
      "garuda-linux/tools" = group // {
        description = "Infrastructure and build tools.";
        name = "Tools";
        parent = "garuda-linux";
      };
      "garuda-linux/website" = group // {
        description = "Code of the Garuda Linux websites.";
        mentions_disabled = false;
        name = "Websites";
        parent = "garuda-linux";
      };
    };
    projects = {
      "garuda-linux/applications/QDarkStyleSheet" = project // {
        archived = true;
        ci_config_path = "";
        description = "A dark style sheet for QtWidgets application ";
        name = "QDarkStyleSheet";
        request_access_enabled = true;
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/applications/btrfs-assistant" = project // {
        archived = true;
        builds_access_level = "disabled";
        ci_config_path = "";
        default_branch = "main";
        description = "An application for managing BTRFS subvolumes and Snapper snapshots";
        issues_access_level = "disabled";
        merge_requests_access_level = "disabled";
        name = "BTRFS Assistant";
        request_access_enabled = true;
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/applications/discourse-chat-integration" = project // {
        archived = true;
        ci_config_path = "";
        description = "Forked discourse-chat-integration without Telegram group spam";
        name = "discourse-chat-integration";
        request_access_enabled = true;
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/applications/firefly" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Upcoming GUI package manager for Garuda Linux, built on in-house tools like garuda-update.";
        name = "Firefly";
        topics = [
          "garuda-linux"
          "gui"
          "package-manager"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/applications/garuda-assistant" = project // {
        archived = true;
        ci_config_path = "";
        description = "An application which helps with a lot of system maintenance tasks on Garuda Linux";
        name = "Garuda Assistant";
        request_access_enabled = true;
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/applications/garuda-boot-options" = project // {
        archived = true;
        description = "A boot options utility for Garuda Linux";
        name = "Garuda Boot Options";
        request_access_enabled = true;
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/applications/garuda-boot-repair" = project // {
        archived = true;
        description = "A GRUB repair utility for Garuda Linux";
        name = "Garuda Boot Repair";
        request_access_enabled = true;
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/applications/garuda-downloader" = project // {
        archived = true;
        ci_config_path = "";
        description = "A downloading utility for Garuda isos which is able to use existing isos as source, downloading only differences between files using Zsync2";
        name = "Garuda Downloader";
        request_access_enabled = true;
      };
      "garuda-linux/applications/garuda-gamer" = project // {
        archived = true;
        ci_config_path = "";
        description = "A gamer app for Garuda Linux";
        name = "Garuda Gamer";
        request_access_enabled = true;
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/applications/garuda-network-assistant" = project // {
        archived = true;
        description = "A network assistant utility for Garuda Linux";
        name = "Garuda Network Assistant";
        request_access_enabled = true;
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/applications/garuda-nix-manager" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Manager for Garuda Nix Subsystem installations.";
        name = "Garuda Nix Manager";
        topics = [
          "garuda-linux"
          "garuda-nix-subsystem"
          "nix"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/applications/garuda-settings-manager" = project // {
        archived = true;
        description = "Settings manager for Garuda Linux";
        name = "Garuda Settings Manager";
        request_access_enabled = true;
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/applications/garuda-setup-assistant" = project // {
        ci_config_path = "";
        description = "A setup assistant for Garuda Linux.";
        name = "Garuda Setup Assistant";
        topics = [
          "garuda-linux"
          "setup-assistant"
        ];
        push_rules = {
          commit_message_regex = "";
          prevent_secrets = true;
        };
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/applications/garuda-system-maintenance" = project // {
        ci_config_path = "";
        description = "System maintenance utility for Garuda Linux.";
        name = "Garuda System Maintenance";
        topics = [
          "garuda-linux"
          "system-maintenance"
        ];
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/applications/garuda-upgrade-adviser" = project // {
        archived = true;
        ci_config_path = "";
        description = "Upgrade adviser for Garuda Linux";
        name = "garuda-upgrade-adviser";
        request_access_enabled = true;
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/applications/garuda-welcome" = project // {
        archived = true;
        description = "A welcome application for Garuda Linux";
        name = "Garuda Welcome";
        request_access_enabled = true;
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/applications/linux-garuda" = project // {
        build_timeout = 10800;
        ci_config_path = "";
        default_branch = "main";
        description = "CachyOS kernel, ensured to always build against all Nvidia drivers GHT offers.";
        name = "Linux Garuda";
        topics = [
          "cachyos"
          "garuda-linux"
          "kernel"
          "nvidia"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/applications/mhwd-db-garuda" = project // {
        archived = true;
        default_branch = "garuda-configs";
        description = "MHWD-db for Garuda Linux";
        issue_branch_template = "";
        name = "mhwd-db-garuda";
        request_access_enabled = true;
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/applications/mhwd-garuda" = project // {
        archived = true;
        description = "MHWD for Garuda Linux";
        name = "MHWD Garuda";
        request_access_enabled = true;
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/applications/snapper-tools" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "A highly opinionated Snapper GUI and CLI.";
        name = "Snapper Tools";
        topics = [
          "btrfs"
          "garuda-linux"
          "Snapper"
          "snapshots"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/applications/toolbox" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "A collection of useful tools to manage your Garuda Linux system.";
        name = "Toolbox";
        topics = [
          "angular"
          "electron"
          "garuda-linux"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/archive" = project // {
        ci_config_path = "";
        description = "Archive for deprecated repositories.";
        name = "Archive";
        topics = [
          "archive"
          "garuda-linux"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/changelogs" = project // {
        ci_config_path = "";
        description = "Changes between ISO releases, upcoming changes and the to-do list.";
        name = "Changelogs and To-Do";
        topics = [
          "changelog"
          "garuda-linux"
        ];
        protected_branches = {
          master = branch { force = true; } // {
            allowed_to_push = [
              { access_level = "developer"; }
              { access_level = "maintainer"; }
              { user_id = 41787099; }
            ];
          };
        };
      };
      "garuda-linux/code-of-conduct" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "The Code of Conduct for all Garuda Linux spaces.";
        name = "Code of Conduct";
        topics = [
          "code-of-conduct"
          "garuda-linux"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/firedragon/builder" = project // {
        archived = true;
        ci_config_path = "";
        ci_default_git_depth = 20;
        default_branch = "main";
        description = "Providing automated builds for FireDragon via CI";
        name = "Builder";
        request_access_enabled = true;
        topics = [
          "build-system"
          "ci"
          "firedragon"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/firedragon/documentation" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Documentation and [landing page](https://firedragon.garudalinux.org) of the FireDragon browser.";
        name = "Documentation";
        topics = [
          "documentation"
          "firedragon"
          "garuda-linux"
          "mdbook"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/firedragon/firedragon12" = project // {
        archived = true;
        build_timeout = 7200;
        ci_config_path = "";
        ci_default_git_depth = 20;
        default_branch = "main";
        description = "This repository contains the source of FireDragon version 12 based on the new Floorp 12 build system.";
        name = "FireDragon 12";
        pages_access_level = "private";
        request_access_enabled = true;
        topics = [
          "firedragon"
          "floorp"
          "garuda-linux"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/firedragon/firedragon13" = firedragon // {
        description = "FireDragon is a cross-platform, feature-rich and privacy-focused web browser.";
        name = "FireDragon v13";
      };
      "garuda-linux/firedragon/firedragon14" = firedragon // {
        description = "FireDragon is a cross-platform, feature-rich and privacy-focused web browser.";
        name = "FireDragon v14";
        keep_latest_artifact = false;
        push_rules = {
          commit_message_regex = "^(?:(?:build|bump|chore|ci|docs|feat|fix|perf|refactor|release|revert|style|test)(?:\\(\\S+\\))?!?:\\s.+|Revert \".*|Merge .*|Squashed .*)$";
          prevent_secrets = false;
        };
      };
      "garuda-linux/firedragon/org.garudalinux.firedragon" = project // {
        ci_config_path = "";
        description = "Flatpak manifest of FireDragon. It is maintained in the upstream repository, so do not push here.";
        name = "Flatpak Manifest";
        topics = [
          "firedragon"
          "flatpak"
          "garuda-linux"
        ];
        push_rules = {
          commit_message_regex = "";
          prevent_secrets = true;
        };
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/firedragon/settings" = project // {
        archived = true;
        description = "All the settings files that form the core of FireDragon";
        name = "FireDragon settings";
        request_access_enabled = true;
        topics = [
          "firedragon"
          "fork"
          "librewolf"
          "privacy"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/firedragon/skin" = project // {
        ci_config_path = "";
        description = "Skin of the FireDragon browser, based on [Lepton](https://github.com/black7375/Firefox-UI-Fix).";
        name = "Skin";
        topics = [
          "firedragon"
          "Firefox-theme"
          "garuda-linux"
          "Lepton"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/firedragon/startpage" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Fork of the Garuda Linux startpage, integrated into FireDragon.";
        forked_from_project_id = 62501520;
        mr_default_target_self = false;
        name = "Startpage";
        topics = [
          "firedragon"
          "garuda-linux"
          "startpage"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/garuda-nix" = project // {
        allow_merge_on_skipped_pipeline = false;
        ci_config_path = "";
        default_branch = "main";
        description = "A flake enabling dual-boot, same-partition Garuda/NixOS as well as standalone NixOS setups, see its [documentation](https://nix.garudalinux.org) ❄️🦅";
        name = "Garuda Nix";
        suggestion_commit_message = "";
        topics = [
          "garuda-linux"
          "nix-flake"
          "nixos"
        ];
        protected_branches = {
          main = branch {
            force = true;
            push = "developer";
            merge = "developer";
          };
        };
      };
      "garuda-linux/infra-nix" = project // {
        allow_merge_on_skipped_pipeline = false;
        ci_config_path = "";
        default_branch = "main";
        description = "Nix-based infrastructure of Garuda Linux, described in its [documentation](https://docs.garudalinux.net).";
        infrastructure_access_level = "private";
        name = "Infrastructure Nix";
        suggestion_commit_message = "";
        topics = [
          "colmena"
          "garuda-linux"
          "iac"
          "infrastructure"
          "nixos"
          "opentofu"
          "terraform"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/infrastructure" = project // {
        archived = true;
        ci_config_path = "";
        ci_default_git_depth = 20;
        default_branch = "main";
        description = "Holds Ansible and docker-compose configurations used by our infrastructure (retired!)";
        name = "Infrastructure";
        request_access_enabled = true;
        topics = [
          "ansible"
          "docker-compose"
          "infrastructure"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/pkgbuilds" = project // {
        allow_merge_on_skipped_pipeline = false;
        build_git_strategy = "clone";
        ci_config_path = "";
        default_branch = "main";
        description = "PKGBUILDs of all Garuda Linux packages, as well as text files for smaller packages.";
        merge_method = "ff";
        name = "PKGBUILDs";
        suggestion_commit_message = "";
        topics = [
          "arch-linux"
          "garuda-linux"
          "pkgbuilds"
          "repository"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/pkgbuilds-aur" = project // {
        allow_merge_on_skipped_pipeline = false;
        archived = true;
        build_git_strategy = "clone";
        ci_config_path = "";
        ci_default_git_depth = 20;
        default_branch = "main";
        description = "This is an upcoming repository that provides a curated list of AUR packages";
        merge_method = "ff";
        name = "Not So Chaotic-AUR";
        request_access_enabled = true;
        suggestion_commit_message = "";
        topics = [
          "aur"
          "chaotic-aur"
          "garuda-linux"
          "pkgbuild"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/themes-and-settings/artwork/beautyline" = project // {
        ci_config_path = "";
        description = "BeautyLine icon theme for Garuda Linux.";
        name = "BeautyLine";
        topics = [
          "garuda-linux"
          "icon-theme"
        ];
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/themes-and-settings/artwork/calamares-branding-garuda" = project // {
        description = "Calamares branding for Garuda Linux.";
        name = "Calamares Branding Garuda";
        topics = [
          "branding"
          "calamares"
          "garuda-linux"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-backgrounds" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Backgrounds for Garuda Linux.";
        name = "Garuda Backgrounds";
        topics = [
          "garuda-linux"
          "wallpapers"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-icons" = project // {
        description = "Icons for Garuda Linux.";
        name = "Garuda Icons";
        topics = [
          "garuda-linux"
          "icons"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-wallpapers" = project // {
        description = "Wallpapers for Garuda Linux.";
        name = "Garuda Wallpapers";
        topics = [
          "garuda-linux"
          "wallpapers"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-wallpapers-2021" = project // {
        ci_config_path = "";
        description = "Garuda Linux wallpapers, 2021 edition.";
        name = "Garuda Wallpapers 2021";
        topics = [
          "garuda-linux"
          "wallpapers"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-wallpapers-2022" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Garuda Linux wallpapers, 2022 edition.";
        name = "Garuda Wallpapers 2022";
        topics = [
          "garuda-linux"
          "wallpapers"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-wallpapers-contest-2024" = project // {
        description = "Garuda Linux wallpapers, 2024 contest edition.";
        ci_config_path = "";
        default_branch = "main";
        name = "Garuda Wallpapers Contest 2024";
        topics = [
          "garuda-linux"
          "wallpapers"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-wallpapers-extra" = project // {
        ci_config_path = "";
        description = "Extra wallpapers for Garuda Linux, not part of garuda-wallpapers.";
        name = "Garuda Wallpapers Extra";
        topics = [
          "garuda-linux"
          "wallpapers"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-wallpapers-honeycombs" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Garuda Linux wallpapers, honeycombs edition.";
        name = "Garuda Wallpapers Honeycombs";
        topics = [
          "garuda-linux"
          "wallpapers"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/grub-theme-garuda" = project // {
        description = "GRUB theme for Garuda Linux.";
        name = "GRUB Theme Garuda";
        topics = [
          "garuda-linux"
          "grub-theme"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/grub-theme-garuda-dr460nized" = project // {
        ci_config_path = "";
        description = "GRUB theme for Garuda Linux, featuring dragons.";
        name = "GRUB Theme Garuda Dr460nized";
        topics = [
          "dr460nized"
          "garuda-linux"
          "grub-theme"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/plymouth-theme-dr460nized" = project // {
        ci_config_path = "";
        description = "Plymouth theme for Garuda Linux (dr460nized).";
        name = "Plymouth Theme Dr460nized";
        topics = [
          "dr460nized"
          "garuda-linux"
          "plymouth-theme"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/plymouth-theme-garuda" = project // {
        description = "Plymouth theme for Garuda Linux.";
        name = "Plymouth Theme Garuda";
        topics = [
          "garuda-linux"
          "plymouth-theme"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/plymouth-theme-garuda-bgrt" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Plymouth theme for Garuda Linux, using the UEFI logo.";
        name = "Plymouth Theme Garuda BGRT";
        topics = [
          "bgrt"
          "garuda-linux"
          "plymouth-theme"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/plymouth-theme-garuda-purple" = project // {
        ci_config_path = "";
        description = "Plymouth theme for Garuda Linux (purple).";
        name = "Plymouth Theme Garuda Purple";
        topics = [
          "garuda-linux"
          "plymouth-theme"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/plymouth-theme-mokka" = project // {
        ci_config_path = "";
        description = "Plymouth theme for Garuda Linux (mokka).";
        name = "Plymouth Theme Mokka";
        topics = [
          "garuda-linux"
          "mokka"
          "plymouth-theme"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/sddm-sweet" = project // {
        description = "Mirror of the Sweet SDDM theme, including the Plasma 6 files only published on Pling.";
        ci_config_path = "";
        default_branch = "main";
        name = "SDDM Sweet";
        topics = [
          "garuda-linux"
          "mirror"
          "sddm-theme"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/themes-and-settings/garuda-wallpapers-contest-2026" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Garuda Linux wallpapers, 2026 contest edition.";
        name = "Garuda Wallpapers Contest 2026";
        topics = [
          "garuda-linux"
          "wallpapers"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-blackarch" = project // {
        ci_config_path = "";
        description = "BlackArch settings for Garuda Linux.";
        name = "Garuda BlackArch";
        topics = [
          "blackarch"
          "garuda-linux"
          "settings"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-browser-settings" = project // {
        description = "Browser settings for Garuda Linux.";
        name = "Garuda Browser Settings";
        topics = [
          "browser"
          "garuda-linux"
          "settings"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-bspwm-settings" = project // {
        ci_config_path = "";
        description = "bspwm settings for Garuda Linux.";
        name = "Garuda bspwm Settings";
        topics = [
          "bspwm"
          "dotfiles"
          "garuda-linux"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-cinnamon-settings" = project // {
        ci_config_path = "";
        description = "Cinnamon settings for Garuda Linux.";
        name = "Garuda Cinnamon Settings";
        topics = [
          "cinnamon"
          "dotfiles"
          "garuda-linux"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-common-settings" = project // {
        ci_config_path = "";
        description = "Common settings of all Garuda Linux editions.";
        name = "Garuda Common Settings";
        topics = [
          "common"
          "garuda-linux"
          "system-configuration"
        ];
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-cosmic-settings" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "COSMIC settings for Garuda Linux.";
        name = "Garuda COSMIC Settings";
        topics = [
          "cosmic"
          "dotfiles"
          "garuda-linux"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-dr460nized" = project // {
        allow_merge_on_skipped_pipeline = true;
        ci_config_path = "";
        default_branch = "main";
        description = "Dr460nized settings for Garuda Linux.";
        issue_branch_template = "";
        name = "Garuda Dr460nized";
        suggestion_commit_message = "";
        topics = [
          "dotfiles"
          "dr460nized"
          "garuda-linux"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-gnome-settings" = project // {
        description = "GNOME settings for Garuda Linux.";
        name = "Garuda GNOME Settings";
        topics = [
          "dotfiles"
          "garuda-linux"
          "gnome"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-hyprland-settings" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Hyprland settings for Garuda Linux.";
        name = "Garuda Hyprland Settings";
        topics = [
          "dotfiles"
          "garuda-linux"
          "hyprland"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-i3-settings" = project // {
        description = "i3 settings for Garuda Linux.";
        name = "Garuda i3 Settings";
        topics = [
          "dotfiles"
          "garuda-linux"
          "i3wm"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-lxqt-kwin-settings" = project // {
        description = "LXQt-KWin settings for Garuda Linux.";
        name = "Garuda LXQt-KWin Settings";
        topics = [
          "dotfiles"
          "garuda-linux"
          "lxqt-kwin"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-mate-settings" = project // {
        ci_config_path = "";
        description = "MATE settings for Garuda Linux.";
        name = "Garuda MATE Settings";
        topics = [
          "dotfiles"
          "garuda-linux"
          "mate-desktop"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-mokka" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Mokka settings for Garuda Linux.";
        name = "Garuda Mokka";
        topics = [
          "dotfiles"
          "garuda-linux"
          "mokka"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-qtile-settings" = project // {
        ci_config_path = "";
        description = "Qtile settings for Garuda Linux.";
        name = "Garuda Qtile Settings";
        topics = [
          "dotfiles"
          "garuda-linux"
          "qtile"
        ];
      };
      "garuda-linux/themes-and-settings/settings/garuda-sway-settings" = project // {
        ci_config_path = "";
        description = "Sway settings for Garuda Linux.";
        name = "Garuda Sway Settings";
        topics = [
          "dotfiles"
          "garuda-linux"
          "sway"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-wayfire-settings" = project // {
        ci_config_path = "";
        description = "Wayfire settings for Garuda Linux.";
        name = "Garuda Wayfire Settings";
        topics = [
          "dotfiles"
          "garuda-linux"
          "Wayfire"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-xfce-settings" = project // {
        description = "Xfce settings for Garuda Linux.";
        name = "Garuda Xfce Settings";
        topics = [
          "dotfiles"
          "garuda-linux"
          "xfce"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/performance-tweaks" = project // {
        telegram = null;
        ci_config_path = "";
        description = "Performance tweaks for Garuda Linux.";
        name = "Performance Tweaks";
        topics = [
          "garuda-linux"
          "performance"
          "settings"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/powersave-tweaks" = project // {
        telegram = null;
        ci_config_path = "";
        description = "Power saving tweaks for Garuda Linux.";
        name = "Powersave Tweaks";
        topics = [
          "garuda-linux"
          "powersave"
          "settings"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/tools/buildiso-docker" = project // {
        ci_config_path = "";
        description = "garuda-tools for building ISOs in a Docker container.";
        name = "Buildiso Docker";
        topics = [
          "buildiso"
          "docker"
          "garuda-linux"
          "iso"
        ];
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/tools/chaotic-manager" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Build tools of the Chaotic-AUR 4.0 infrastructure, described in its [documentation](https://chaotic-manager.pages.dev).";
        name = "Chaotic Manager";
        topics = [
          "build-system"
          "chaotic-aur"
          "docker"
          "garuda-linux"
        ];
        protected_branches = {
          main = branch {
            force = true;
            push = "developer";
            merge = "developer";
          };
        };
      };
      "garuda-linux/tools/chaotic-portable-builder" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "A simple local and test builder using Podman, compatible with the Chaotic-AUR 4.0 infrastructure.";
        name = "Chaotic Portable Builder";
        topics = [
          "chaotic-aur"
          "garuda-linux"
          "podman"
        ];
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/tools/garuda-distrobox" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Distrobox image for Garuda with most important packages preinstalled.";
        issue_branch_template = "";
        name = "Garuda Distrobox";
        topics = [
          "distrobox"
          "garuda-linux"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/tools/garuda-ng" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Angular component library of the Garuda Linux websites, described in its [documentation](https://garuda-ng.pages.dev). CI runs on GitHub Actions for historical reasons.";
        issue_branch_template = "";
        name = "Garuda Angular Components";
        topics = [
          "angular"
          "component-library"
          "garuda-linux"
          "typescript"
        ];
        protected_branches = {
          "build/another-deps-update" = branch { };
        };
      };
      "garuda-linux/tools/garuda-tools" = project // {
        description = "Tools for building Garuda Linux ISOs.";
        name = "Garuda Tools";
        topics = [
          "buildiso"
          "garuda-linux"
          "iso"
        ];
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/tools/garuda-tools-livecd" = project // {
        description = "Garuda Linux tools for live CDs.";
        name = "Garuda Tools LiveCD";
        topics = [
          "garuda-linux"
          "iso"
          "livecd"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/tools/gitlab-ci-commons" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Common CI templates imported by the Garuda Linux repositories.";
        name = "GitLab CI Commons";
        topics = [
          "cicd"
          "garuda-linux"
          "gitlab-ci"
          "template"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/tools/image-builder" = project // {
        allow_merge_on_skipped_pipeline = false;
        ci_config_path = "";
        ci_pipeline_variables_minimum_override_role = "no_one_allowed";
        default_branch = "main";
        description = "Mkosi-based setup for building Garuda ISO, qcow, OCI images and more 📀";
        merge_method = "ff";
        name = "Image Builder";
        suggestion_commit_message = "";
        topics = [
          "garuda-linux"
          "image"
          "iso"
          "mkosi"
          "oci"
        ];
        push_rules = {
          commit_message_regex = "(?-m)^((fixup|squash|amend)! )*([a-z]+\\((distrobox|lima|vm|recovery|nspawn|oci|uki|iso|layers|base|root|desktop|live|drivers|live-initrd|build|secureboot|container|installer|openqa|scripts|ci|docs|deps|cinnamon|cosmic|dr460nized-gaming|dr460nized|gnome|hyprland|i3|kde-lite|mokka|sway|xfce)(, ?[a-z0-9-]+)*\\)!?: |(bump|ci): |Merge |Revert \")";
          prevent_secrets = false;
        };
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/tools/iso-profiles" = project // {
        build_timeout = 14400;
        ci_config_path = "";
        description = "ISO profiles for Garuda Linux.";
        name = "ISO Profiles";
        topics = [
          "buildiso"
          "garuda-linux"
          "iso"
        ];
        protected_branches = {
          master = branch {
            force = true;
            push = "developer";
          };
        };
      };
      "garuda-linux/tools/matterbridge" = project // {
        ci_config_path = "";
        description = "Matterbridge fork which supports bridging into Discourse.";
        name = "Matterbridge";
        topics = [
          "chat-bridge"
          "discourse"
          "garuda-linux"
          "matterbridge"
        ];
        push_rules = {
          commit_message_regex = "";
          prevent_secrets = false;
        };
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/tools/nyx" = project // {
        archived = true;
        ci_config_path = "";
        ci_default_git_depth = 20;
        default_branch = "main";
        name = "Nyx";
        request_access_enabled = true;
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/tools/os-autoinst-distri-garuda" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "openQA test cases and needles for automatically testing new Garuda Linux ISOs.";
        name = "openQA";
        topics = [
          "garuda-linux"
          "iso"
          "openqa"
          "testing"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/tools/renovate-runner" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Contains the Renovate runner for the Garuda Linux GitLab org.";
        name = "Renovate Runner";
        topics = [
          "cicd"
          "dependency"
          "garuda-linux"
          "renovate"
        ];
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/website/garuda" = project // {
        archived = true;
        ci_config_path = "";
        description = "Garudalinux.org website code";
        name = "Homepage";
        request_access_enabled = true;
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/website/garuda-angular" = project // {
        archived = true;
        ci_config_path = "";
        description = "New Angular website for Garuda Linux";
        name = "Garuda-Angular";
        request_access_enabled = true;
        protected_branches = {
          master = branch { push = "developer"; };
        };
      };
      "garuda-linux/website/homepage-rework" = project // {
        archived = true;
        ci_config_path = "";
        ci_default_git_depth = 20;
        default_branch = "main";
        description = "This is the space for collaboration of everyone involved with the reworked homepage (https://gitlab.com/garuda-linux/website/garuda/-/issues/11)";
        name = "Upcoming new website";
        request_access_enabled = true;
        topics = [
          "garuda-linux"
          "website"
        ];
        protected_branches = {
          main = branch { push = "developer"; };
        };
      };
      "garuda-linux/website/startpage-v2" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Configuration of the [Garuda Linux startpage](https://start.garudalinux.org).";
        name = "Startpage v2";
        topics = [
          "angular"
          "garuda-linux"
          "startpage"
        ];
        protected_branches = {
          main = branch {
            force = true;
            push = "developer";
          };
        };
      };
      "garuda-linux/website/website-catppuccin" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Code for the Garuda Linux website, rewritten in Angular using the garuda-ng components library. Uses Catppuccin Mocha/Latte as colors.";
        name = "Website";
        topics = [
          "angular"
          "catppuccin"
          "garuda-linux"
          "typescript"
        ];
        protected_branches = {
          main = branch {
            force = true;
            push = "developer";
          };
        };
      };
      "garuda-linux/website/wiki" = project // {
        archived = true;
        ci_config_path = "";
        description = "Git repo of our Wiki - contributions welcome!";
        name = "Wiki";
        request_access_enabled = true;
        protected_branches = {
          master = branch { push = "developer"; };
        };
      };
      "garuda-linux/website/wiki-astro" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Wiki.js ported to Astro and Starlight, deployed to [Cloudflare Pages](https://wiki-astro-bi8.pages.dev).";
        name = "Wiki Astro";
        topics = [
          "astro"
          "garuda-linux"
          "starlight"
          "wiki"
        ];
        protected_branches = {
          main = branch {
            force = true;
            push = "developer";
          };
        };
      };
    };
  };
}
