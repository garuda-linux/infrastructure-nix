{
  runCommand,
  opentofu,
  stack,
  config,
}:
let
  providers = {
    cloudflare = p: [
      p.cloudflare_cloudflare
      p.hashicorp_time
    ];
    github = p: [ p.integrations_github ];
    gitlab = p: [
      p.gitlabhq_gitlab
      p.carlpett_sops
    ];
    hetzner = p: [
      p.hetznercloud_hcloud
      p.hashicorp_random
    ];
  };
in
runCommand "tofu-validate-${stack}"
  {
    nativeBuildInputs = [ (opentofu.withPlugins providers.${stack}) ];
  }
  ''
    cp ${config} config.tf.json

    # Offline, so against the provider nixpkgs ships. CI validates the pinned one.
    sed -E '/^[[:space:]]+version[[:space:]]*=/d' ${./stacks/${stack}/versions.tf} > versions.tf
    export HOME="$TMPDIR" TF_VAR_state_passphrase=offline-validate-only
    tofu init -backend=false -input=false
    tofu validate
    touch "$out"
  ''
