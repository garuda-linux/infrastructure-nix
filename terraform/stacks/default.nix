# One config.tf.json per <stack>/default.nix.
{ pkgs, terranix }:
let
  inherit (pkgs) lib;

  mkStack =
    name:
    terranix.lib.terranixConfiguration {
      inherit pkgs;
      extraArgs = {
        helpers = import ../lib/helpers.nix;
        tf = import ../lib/tf.nix { inherit lib; };
      };
      modules = [
        ./${name}
        (import ./backend.nix name)
        ./sops.nix
      ];
    };
in
lib.genAttrs (lib.attrNames (
  lib.filterAttrs (name: type: type == "directory" && builtins.pathExists ./${name}/default.nix) (
    builtins.readDir ./.
  )
)) mkStack
