{ inputs, ... }:
{
  perSystem =
    { lib, pkgs, ... }:
    let
      stacks = import ./stacks {
        inherit pkgs;
        inherit (inputs) terranix;
      };
      tools = import ./tools.nix { inherit pkgs; };
    in
    {
      packages = lib.mapAttrs' (name: lib.nameValuePair "terraform-${name}") stacks // {
        inherit (tools)
          gl-avatars
          tf
          tf-backup
          tf-secrets
          with-secrets
          ;
      };

      checks =
        lib.mapAttrs' (
          stack: config:
          lib.nameValuePair "tofu-validate-${stack}" (
            pkgs.callPackage ./tofu-validate.nix { inherit stack config; }
          )
        ) stacks
        // {
          terraform-lib-tests = pkgs.callPackage ./tests.nix { };
        };
    };
}
