{ common, ... }:
let
  inherit (common)
    branch
    group
    members
    project
    ;
in
{
  gitlab = {
    groups = {
      garuda-linux = group // {
        allow_merge_on_skipped_pipeline = false;
        description = "Garuda Linux is a feature rich and easy to use Linux distribution.";
        membership_lock = false;
        mentions_disabled = false;
        name = "Garuda Linux 🦅";
        only_allow_merge_if_all_discussions_are_resolved = false;
        only_allow_merge_if_pipeline_succeeds = false;
        prevent_forking_outside_group = false;
        prevent_sharing_groups_outside_hierarchy = false;
        project_creation_level = "maintainer";
        subgroup_creation_level = "owner";
        inherit (project) push_rules;
        members = members {
          developer = [ "temeraire-cx" ];
          maintainer = [
            "AnkurAlpha"
            "BluishHumility"
            "FGD-Garuda"
            "PedroHLC"
            "Technetium1"
            "Yorper"
            "dalto.8"
            "f1l0"
          ];
          minimal = [ "jonathon" ];
          owner = [
            "JustTNE"
            "SGSm"
            "dal.delmonico"
            "dr460nf1r3"
          ];
          reporter = [ "zoeruda" ];
        };
      };
      "garuda-linux/applications" = group // {
        description = "Most of our distro's applications can be found here";
        name = "Applications";
        parent = "garuda-linux";
      };
      "garuda-linux/firedragon" = group // {
        description = "The new home of the FireDragon browser";
        name = "FireDragon";
        parent = "garuda-linux";
        members = members {
          maintainer = [ "stefanwimmer128" ];
          owner = [ "dr460nf1r3" ];
        };
      };
      "garuda-linux/themes-and-settings" = group // {
        description = "Contains theming and settings sources, as well as artwork";
        name = "Themes and Settings";
        parent = "garuda-linux";
      };
      "garuda-linux/themes-and-settings/artwork" = group // {
        description = "Artwork for Garuda Linux";
        name = "Artwork";
        parent = "garuda-linux/themes-and-settings";
      };
      "garuda-linux/themes-and-settings/settings" = group // {
        description = "Settings for Garuda Linux";
        name = "Settings";
        parent = "garuda-linux/themes-and-settings";
      };
      "garuda-linux/tools" = group // {
        description = "The right place for infra- and build-related tools";
        name = "Tools";
        parent = "garuda-linux";
      };
      "garuda-linux/website" = group // {
        description = "Code for our web presences";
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
        description = "Upcoming GUI package manager for Garuda Linux, utilizing in-house tools like garuda-update.";
        name = "Firefly";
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
        description = "Manager for Garuda Nix Subsystem installations";
        name = "Garuda Nix Manager";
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
        description = "A setup assistant for Garuda Linux";
        name = "Garuda Setup Assistant";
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
        description = "Garuda Linux system maintenance utility";
        name = "Garuda System Maintenance";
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
        description = "CachyOS kernel ensured to always build against nvidia-open-dkms";
        name = "Linux Garuda";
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
        description = "A highly opinionated Snapper GUI and CLI";
        name = "Snapper Tools";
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
        description = "An archive-like repository serving as space for deprecated repositories";
        name = "Archive";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/changelogs" = project // {
        ci_config_path = "";
        description = "Lists of changes between ISO releases";
        name = "Changelogs and To-Do";
        topics = [ "Past & upcoming changelogs + To-Do list" ];
        protected_branches = {
          master = branch { force = true; } // {
            allowed_to_push = [
              { access_level = "maintainer"; }
              { user_id = 41787099; }
            ];
          };
        };
      };
      "garuda-linux/code-of-conduct" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "This is the Code of Conduct for all Garuda Linux spaces";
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
        members = members { maintainer = [ "stefanwimmer128" ]; };
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/firedragon/documentation" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Documentation/landing page for the FireDragon browser";
        name = "Documentation";
        topics = [
          "documentation"
          "firedragon"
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
      "garuda-linux/firedragon/firedragon13" = project // {
        allow_merge_on_skipped_pipeline = false;
        build_timeout = 7200;
        ci_config_path = "";
        default_branch = "main";
        description = "FireDragon is a cross-platform, feature-rich and privacy-focused web browser";
        name = "FireDragon v13";
        suggestion_commit_message = "";
        topics = [
          "browser"
          "firedragon"
          "firefox"
          "garuda-linux"
          "privacy"
        ];
        push_rules = {
          commit_message_regex = "^((Merge .*)|(Revert \".*\")|(feat|fix|chore|docs|refactor|test|build|perf|ci|style|release|revert)(\\([a-z0-9._/\\-@]+\\))?!?:\\s.+)$";
          prevent_secrets = true;
        };
        members = members { owner = [ "stefanwimmer128" ]; };
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/firedragon/org.garudalinux.firedragon" = project // {
        ci_config_path = "";
        description = "Flatpak manifest for the FireDragon Flatpak (**maintained on upstream repo, don't push here!**)";
        name = "Flatpak manifest";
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
        members = members {
          maintainer = [ "FGD-Garuda" ];
          owner = [ "dr460nf1r3" ];
        };
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/firedragon/skin" = project // {
        ci_config_path = "";
        description = "Skin for FireDragon browser, based on Lepton (https://github.com/black7375/Firefox-UI-Fix)";
        name = "Skin";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/firedragon/startpage" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Fork of Garuda Linux Startpage for integration in FireDragon";
        forked_from_project_id = 62501520;
        mr_default_target_self = false;
        name = "Startpage";
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/garuda-nix" = project // {
        allow_merge_on_skipped_pipeline = false;
        ci_config_path = "";
        default_branch = "main";
        description = "A flake enabling dual-boot, same-partition Garuda/NixOS as well as standalone NixOS setups ❄️🦅\r\nDocumentation available at https://nix.garudalinux.org!";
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
        description = "Contains files used in our Nix-based infrastructure. Access the documentation here: https://docs.garudalinux.net";
        infrastructure_access_level = "private";
        name = "Infrastructure Nix";
        suggestion_commit_message = "";
        topics = [
          "iac"
          "infrastructure"
          "nixos"
        ];
        members = members { maintainer = [ "pereirajalex" ]; };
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
        description = "Holds all of our PKGBUILDs as well as text files for smaller packages";
        merge_method = "ff";
        name = "PKGBUILDs";
        suggestion_commit_message = "";
        topics = [
          "garuda-linux"
          "pkgbuilds"
          "repository"
        ];
        members = members { maintainer = [ "stefanwimmer128" ]; };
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
        description = "BeautyLine icon theme for Garuda Linux";
        name = "BeautyLine";
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/themes-and-settings/artwork/calamares-branding-garuda" = project // {
        description = "Calamares branding for Garuda Linux";
        name = "calamares-branding-garuda";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-backgrounds" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Backgrounds for garuda";
        name = "Garuda-backgrounds";
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-icons" = project // {
        description = "Icons for Garuda Linux";
        name = "garuda-icons";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-wallpapers" = project // {
        description = "Wallpapers for Garuda Linux";
        name = "garuda-wallpapers";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-wallpapers-2021" = project // {
        ci_config_path = "";
        description = "Garuda Linux wallpapers, 2021 edition";
        name = "garuda-wallpapers-2021";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-wallpapers-2022" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Garuda Linux wallpapers, 2022 edition";
        name = "garuda-wallpapers-2022";
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-wallpapers-contest-2024" = project // {
        ci_config_path = "";
        default_branch = "main";
        name = "Garuda Wallpapers Contest 2024";
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-wallpapers-extra" = project // {
        ci_config_path = "";
        description = "Extra wallpapers for Garuda Linux not present in garuda-wallpapers";
        name = "garuda-wallpapers-extra";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/garuda-wallpapers-honeycombs" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Garuda Linux wallpapers, honeycombs edition";
        name = "garuda-wallpapers-honeycombs";
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/grub-theme-garuda" = project // {
        description = "GRUB theme for Garuda Linux";
        name = "grub-theme-garuda";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/grub-theme-garuda-dr460nized" = project // {
        ci_config_path = "";
        description = "Custom GRUB theme featuring dragons";
        name = "grub-theme-garuda-dr460nized";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/plymouth-theme-dr460nized" = project // {
        ci_config_path = "";
        description = "Plymouth theme for Garuda Linux (dr460nized)";
        name = "plymouth-theme-dr460nized";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/plymouth-theme-garuda" = project // {
        description = "Plymouth theme for Garuda Linux";
        name = "plymouth-theme-garuda";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/plymouth-theme-garuda-bgrt" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Plymouth theme using UEFI logo";
        name = "plymouth-theme-garuda-bgrt";
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/plymouth-theme-garuda-purple" = project // {
        ci_config_path = "";
        description = "Plymouth theme for Garuda Linux (purple)";
        name = "plymouth-theme-garuda-purple";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/plymouth-theme-mokka" = project // {
        ci_config_path = "";
        description = "Plymouth theme for Garuda Linux (mokka)";
        name = "plymouth-theme-mokka";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/artwork/sddm-sweet" = project // {
        ci_config_path = "";
        default_branch = "main";
        name = "sddm-sweet";
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/themes-and-settings/garuda-wallpapers-contest-2026" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "";
        name = "Garuda Wallpapers Contest 2026";
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-blackarch" = project // {
        ci_config_path = "";
        description = "BlackArch settings for Garuda Linux";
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
        description = "Browser settings for Garuda Linux";
        name = "Garuda browser settings";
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
        description = "BSPWM settings for Garuda Linux";
        name = "Garuda BSPWM settings";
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
        description = "Cinnamon settings for Garuda Linux";
        name = "Garuda Cinnamon settings";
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
        description = "Common settings (all editions) for Garuda Linux";
        name = "Garuda common settings";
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
        description = "Settings for Garuda COSMIC edition.";
        name = "Garuda Cosmic Settings";
        protected_branches = {
          main = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-dr460nized" = project // {
        allow_merge_on_skipped_pipeline = true;
        ci_config_path = "";
        default_branch = "main";
        description = "Dr460nized settings for Garuda Linux";
        issue_branch_template = "";
        name = "Garuda Dr460nized";
        suggestion_commit_message = "";
        topics = [
          "dotfiles"
          "dr460nized"
          "garuda-linux"
        ];
        members = members { maintainer = [ "FGD-Garuda" ]; };
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-gnome-settings" = project // {
        description = "GNOME settings for Garuda Linux";
        name = "Garuda GNOME settings";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-hyprland-settings" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Hyprland settings for Garuda Linux";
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
        description = "i3 settings for Garuda Linux";
        name = "Garuda i3 settings";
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
        description = "LXQT-Kwin settings for Garuda Linux";
        name = "Garuda LXQt-Kwin settings";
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
        description = "MATE settings for Garuda Linux\r\n";
        name = "Garuda MATE settings";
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
        description = "Mokka settings for Garuda Linux";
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
        description = "Qtile settings for Garuda Linux";
        name = "Garuda Qtile settings";
        topics = [
          "dotfiles"
          "garuda-linux"
          "qtile"
        ];
      };
      "garuda-linux/themes-and-settings/settings/garuda-sway-settings" = project // {
        ci_config_path = "";
        description = "Sway settings for Garuda Linux";
        name = "Garuda Sway settings";
        topics = [
          "dotfiles"
          "garuda-linux"
          "sway"
        ];
        members = members { maintainer = [ "OdiousImp2604" ]; };
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-wayfire-settings" = project // {
        ci_config_path = "";
        description = "Wayfire settings for Garuda Linux";
        name = "Garuda Wayfire settings";
        topics = [
          "Wayfire"
          "dotfiles"
          "garuda-linux"
        ];
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/themes-and-settings/settings/garuda-xfce-settings" = project // {
        description = "XFCE settings for Garuda Linux";
        name = "Garuda XFCE settings";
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
        description = "Performance tweaks for and Garuda Linux";
        name = "Performance tweaks";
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
        description = "Powersave tweaks for Garuda Linux";
        name = "Powersave tweaks";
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
        description = "Garuda Linux's garuda-tools for building ISOs in a docker container";
        name = "Buildiso Docker";
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/tools/chaotic-manager" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Our new Chaotic-AUR 4.0 infra build tools (https://chaotic-manager.pages.dev)";
        name = "Chaotic Manager";
        topics = [
          "build system"
          "chaotic-aur"
          "docker"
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
        description = "A simple chaotic-v4 infrastructure compatible local/test builder using podman.";
        name = "Chaotic Portable Builder";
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
        description = "This is the Angular component library used for creating websites or other web-related things. CI operating on GitHub actions due to historical reasons.";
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
        description = "Tools for building Garuda Linux iso";
        name = "Garuda Tools";
        protected_branches = {
          master = branch { force = true; };
        };
      };
      "garuda-linux/tools/garuda-tools-livecd" = project // {
        description = "Garuda Linux livecd";
        name = "Garuda Tools LiveCD";
        protected_branches = {
          master = branch { };
        };
      };
      "garuda-linux/tools/gitlab-ci-commons" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Common CI templates to be imported into our repositories, mainly for deduplication and reducing workload when changes to all of them are required.";
        name = "GitLab CI Commons";
        topics = [
          "cicd"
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
          commit_message_regex = "(?-m)^((fixup|squash|amend)! )*([a-z]+\\((distrobox|lima|vm|oci|uki|iso|layers|base|root|desktop|live|drivers|live-initrd|build|secureboot|container|installer|openqa|scripts|ci|docs|deps|cinnamon|cosmic|dr460nized-gaming|dr460nized|gnome|hyprland|i3|kde-lite|mokka|sway|xfce)(, ?[a-z0-9-]+)*\\)!?: |(bump|ci): |Merge |Revert \")";
          prevent_secrets = false;
        };
        protected_branches = {
          main = branch { force = true; };
        };
      };
      "garuda-linux/tools/iso-profiles" = project // {
        build_timeout = 14400;
        ci_config_path = "";
        description = "ISO profiles for Garuda Linux";
        name = "ISO profiles";
        topics = [
          "buildiso"
          "garuda-linux"
          "iso"
        ];
        members = members { maintainer = [ "OdiousImp2604" ]; };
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
        topics = [ "matterbridge" ];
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
        description = "openQA test cases and needles used for automatically testing new Garuda ISO";
        name = "openQA";
        topics = [
          "garuda-linux"
          "openqa"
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
        members = members { maintainer = [ "sumantv26" ]; };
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
        members = members {
          developer = [
            "CarsonBurke"
            "electricelephant"
            "glomar_response"
          ];
        };
        protected_branches = {
          main = branch { push = "developer"; };
        };
      };
      "garuda-linux/website/startpage-v2" = project // {
        ci_config_path = "";
        default_branch = "main";
        description = "Garuda Linux startpage configuration (start.garudalinux.org)";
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
        members = members { developer = [ "glomar_response" ]; };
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
        description = "Wiki.js ported to Astro + Starlight. [Cloudflare pages deployment](https://wiki-astro-bi8.pages.dev).";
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
