{
  description = "Garuda Linux infrastructure flake ❄️";

  inputs = {
    # secrets/ is the infra-nix-secrets submodule, which sops-nix reads at evaluation time
    self.submodules = true;

    # Used by multiple flakes, have them use the same version
    flake-compat.url = "github:edolstra/flake-compat";
    flake-compat.flake = false;

    # Declarative partitioning for nixos-anywhere installs
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    # Relay of the DragonEye app (push notifications and alert history)
    dragoneye.url = "github:dr460nf1r3/dragoneye";
    dragoneye.inputs.chaotic.follows = "";
    dragoneye.inputs.git-hooks.follows = "";
    dragoneye.inputs.nixpkgs.follows = "nixpkgs";
    dragoneye.inputs.treefmt-nix.follows = "";

    # Flake parts for easy flake management
    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    # Home-manager for dotfile management
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Impermanence for keeping things clean
    impermanence.url = "github:nix-community/impermanence";
    impermanence.inputs.home-manager.follows = "home-manager";
    impermanence.inputs.nixpkgs.follows = "nixpkgs";

    # The single source of truth
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    # Infrastructure diagrams
    nix-topology.url = "github:oddlama/nix-topology";
    nix-topology.inputs.flake-parts.follows = "flake-parts";
    nix-topology.inputs.nixpkgs.follows = "nixpkgs";

    # Our mailserver
    nixos-mailserver.url = "gitlab:simple-nixos-mailserver/nixos-mailserver/main";
    nixos-mailserver.inputs.flake-compat.follows = "flake-compat";
    nixos-mailserver.inputs.git-hooks.follows = "";
    nixos-mailserver.inputs.nixpkgs.follows = "nixpkgs";

    # Pre-commit hooks via nix-shell or nix develop
    pre-commit-hooks.url = "github:cachix/git-hooks.nix";
    pre-commit-hooks.inputs.flake-compat.follows = "flake-compat";
    pre-commit-hooks.inputs.nixpkgs.follows = "nixpkgs";

    # Sops-nix for managing secrets
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    # Terraform configurations written in Nix
    terranix.url = "github:terranix/terranix";
    terranix.inputs.flake-parts.follows = "flake-parts";
    terranix.inputs.nixpkgs.follows = "nixpkgs";

    # Formatting
    treefmt-nix.url = "github:numtide/treefmt-nix";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";

    # SSH keys of maintainers
    keys_nico.url = "https://github.com/dr460nf1r3.keys";
    keys_nico.flake = false;
    keys_tne.url = "https://github.com/justtne.keys";
    keys_tne.flake = false;
    keys_frank.url = "https://github.com/fgd-garuda.keys";
    keys_frank.flake = false;
    keys_technetium1.url = "https://github.com/technetium1.keys";
    keys_technetium1.flake = false;
    keys_alexjp.url = "https://github.com/alexjp.keys";
    keys_alexjp.flake = false;
    keys_xiota.url = "https://github.com/xiota.keys";
    keys_xiota.flake = false;
    keys_pedrohlc.url = "https://github.com/pedrohlc.keys";
    keys_pedrohlc.flake = false;
    keys_stefan.url = "https://github.com/stefanwimmer128.keys";
    keys_stefan.flake = false;

    # Sources for custom applications and files
    src-chaotic-portable-builder = {
      type = "gitlab";
      owner = "garuda-linux%2Ftools";
      repo = "chaotic-portable-builder";
      flake = false;
    };
    src-buildiso = {
      type = "gitlab";
      owner = "garuda-linux%2Ftools";
      repo = "buildiso-docker";
      flake = false;
    };
    src-cloudflare-ipv4 = {
      url = "https://www.cloudflare.com/ips-v4";
      flake = false;
    };
    src-cloudflare-authenticated_origin_pull_ca = {
      url = "https://developers.cloudflare.com/ssl/static/authenticated_origin_pull_ca.pem";
      flake = false;
    };

    # Patches
    nixos-patch-nixos-container.url = "https://patch-diff.githubusercontent.com/raw/NixOS/nixpkgs/pull/499574.patch";
    nixos-patch-nixos-container.flake = false;
  };

  outputs =
    {
      flake-parts,
      nixpkgs,
      self,
      ...
    }@inputs:
    let
      perSystem =
        {
          config,
          pkgs,
          self',
          system,
          ...
        }:
        {
          packages =
            let
              pkgs' = pkgs.extend (import ./pkgs/overlay.nix);
            in
            {
              inherit (pkgs') garuda-website;
            };

          devShells =
            let
              inherit (pkgs) lib;

              buildiso = ''
                if ! command -v docker &>/dev/null; then
                  echo "This command requires docker to be installed. Please install Docker and try again."
                  exit 1
                fi
                if ! docker images | grep buildiso &>/dev/null; then
                  docker build ${inputs.src-buildiso} -t buildiso
                fi
                docker run --rm -it --privileged --name buildiso \
                       -v "./buildiso/buildiso:/var/cache/garuda-tools/garuda-chroots/buildiso" \
                       -v "./buildiso/cron:/var/spool/anacron" \
                       -v "./buildiso/pkg:/var/cache/pacman/pkg/" \
                       -v "./buildiso/iso:/var/cache/garuda-tools/garuda-builds/iso/" \
                       -v "./buildiso/logs:/var/cache/garuda-tools/garuda-logs/" \
                       buildiso /bin/bash
              '';

              stormwing = "builds.garudalinux.org";

              commands = [
                {
                  name = "deploy";
                  help = "Builds and switches the servers to the local configuration (args go to colmena apply, e.g. --on aerialis)";
                  text = ''
                    colmena apply "$@"
                  '';
                }
                {
                  name = "clean";
                  help = "Runs the garbage collection on the servers";
                  text = ''
                    colmena exec "$@" -- sudo nh clean all
                  '';
                }
                {
                  name = "update";
                  help = "Bumps flake.lock and deploys it to the servers for the next boot";
                  text = ''
                    nix flake update
                    colmena apply boot "$@"
                  '';
                }
                {
                  name = "restart";
                  help = "Restarts all physical servers";
                  text = ''
                    colmena exec "$@" -- sudo systemctl reboot
                  '';
                }
                {
                  name = "topology";
                  help = "Renders the infrastructure diagrams (nix-topology) to docs/src/topology";
                  text = ''
                    cd "$(git rev-parse --show-toplevel)"
                    out="$(nix build --no-link --print-out-paths .#topology.x86_64-linux.config.output "$@")"
                    mkdir -p docs/src/topology
                    install -m 644 "$out"/*.svg docs/src/topology/
                    echo "Updated $(ls docs/src/topology/*.svg | wc -l) diagrams in docs/src/topology"
                  '';
                }
                {
                  name = "buildiso-remote";
                  help = "Spawns a buildiso shell on the iso-runner builder";
                  text = ''
                    # We are assuming the NixOS user is named the same as the one using it
                    ssh -p220 -t ${stormwing} "buildiso"
                  '';
                }
                {
                  name = "buildiso-local";
                  help = "Spawns a local buildiso shell to build to ./buildiso (needs Docker)";
                  text = buildiso;
                }
                {
                  name = "install-host";
                  help = "Installs a host from the Hetzner rescue system with nixos-anywhere (args: <host> <ip>)";
                  text = ''
                    exec ${
                      lib.getExe (
                        pkgs.writeShellApplication {
                          name = "install-host";
                          runtimeInputs = [
                            pkgs.git
                            pkgs.nixos-anywhere
                            pkgs.openssh
                            pkgs.ssh-to-age
                          ];
                          text = builtins.readFile ./scripts/install-host.sh;
                        }
                      )
                    } "$@"
                  '';
                }
              ];

              commandPackages = map (command: pkgs.writeShellScriptBin command.name command.text) commands;

              gcxPackages = [
                (pkgs.writeShellApplication {
                  name = "gcx";
                  runtimeInputs = [
                    pkgs.bitwarden-cli
                    pkgs.secretspec
                  ];
                  runtimeEnv.GCX_BIN = lib.getExe pkgs.gcx;
                  text = builtins.readFile ./scripts/gcx.sh;
                })
              ];

              commandList = lib.concatMapStrings (command: ''
                printf '  %-15s %s\n' ${lib.escapeShellArg command.name} ${lib.escapeShellArg command.help}
              '') commands;

              sharedPackages = [
                pkgs.colmena
                pkgs.opentofu
                pkgs.git
                pkgs.sops
              ]
              ++ commandPackages
              ++ gcxPackages
              ++ builtins.attrValues {
                inherit (self'.packages)
                  gl-avatars
                  tf
                  tf-backup
                  tf-secrets
                  with-secrets
                  ;
              };

              env = ''
                export LC_ALL="C.UTF-8"
                export NIX_PATH=nixpkgs=${nixpkgs}
                # sops only searches the working directory and its parents for .sops.yaml
                export SOPS_CONFIG="$(git rev-parse --show-toplevel)/secrets/.sops.yaml"
              '';
            in
            {
              default = pkgs.mkShell {
                name = "infra-nix";
                packages = [ pkgs.prek ] ++ sharedPackages;
                shellHook = ''
                  ${env}
                  ${self.checks.${system}.pre-commit-check.shellHook}
                  printf "\033[1;35mWelcome to Garuda's infra-nix shell\033[0m ❄️\n"
                  ${commandList}
                '';
              };
              minimal = pkgs.mkShell {
                name = "minimal";
                packages = sharedPackages;
                shellHook = ''
                  ${env}
                  printf "\033[1;35mWelcome to Garuda's infra-nix minimal shell\033[0m ❄️\n"
                  ${commandList}
                '';
              };
            };

          checks = {
            pre-commit-check = inputs.pre-commit-hooks.lib.${system}.run {
              package = pkgs.prek;
              excludes = [ "\\.svg$" ];
              hooks = {
                check-json.enable = true;
                check-yaml.enable = true;
                convco.enable = true;
                detect-private-keys.enable = true;
                ripsecrets.enable = true;
                treefmt = {
                  enable = true;
                  packageOverrides.treefmt = config.treefmt.build.wrapper;
                };
              };
              src = ./.;
            };
          };

          topology.modules = [ ./nixos/topology.nix ];

          treefmt = {
            programs = {
              actionlint.enable = true;
              deadnix.enable = true;
              nixfmt.enable = true;
              shellcheck.enable = true;
              shfmt.enable = true;
              statix.enable = true;
              terraform.enable = true;
            };
          };
        };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        ./nixos/flake-module.nix
        ./terraform/flake-module.nix
        inputs.nix-topology.flakeModule
        inputs.treefmt-nix.flakeModule
      ];
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      inherit perSystem;
    };
}
