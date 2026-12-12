{ pkgs }:
let
  scripts = ../scripts/terraform;

  tool =
    name: runtimeInputs:
    pkgs.writeShellApplication {
      inherit name runtimeInputs;
      text = builtins.readFile "${scripts}/${name}.sh";
    };
in
with pkgs;
rec {
  tf = tool "tf" [
    coreutils
    git
    jq
    opentofu
    with-secrets
  ];
  tf-backup = tool "tf-backup" [
    coreutils
    git
    sops
    tf
  ];
  gl-avatars = tool "gl-avatars" [
    coreutils
    curl
    git
    jq
    tf
  ];
  tf-secrets = tool "tf-secrets" [
    git
    jq
    sops
    tf
  ];
  with-secrets = tool "with-secrets" [
    git
    sops
  ];
}
