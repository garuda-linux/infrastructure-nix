# The state of stack `name`: its GitLab-managed state in garuda-linux/infra-nix and the encryption of state and plans.
name:
{
  config,
  lib,
  tf,
  ...
}:
let
  inherit (lib.tf) ref;
  state = "https://gitlab.com/api/v4/projects/38120587/terraform/state/${name}";
  encrypted = {
    # HCL's JSON syntax reads a static reference from a bare string, not a "${...}" template.
    method = "method.aes_gcm.state";
    enforced = true;
  };
in
{
  variable.state_passphrase = tf.secret "Passphrase of the state and plan encryption. From sops (TF_VAR_state_passphrase).";

  terraform = {
    # The credentials come from TF_HTTP_USERNAME and TF_HTTP_PASSWORD (from sops, set by tf).
    backend.http = {
      address = state;
      lock_address = "${state}/lock";
      unlock_address = "${state}/lock";
      lock_method = "POST";
      unlock_method = "DELETE";
      retry_wait_min = 5;
    };

    encryption = {
      key_provider.pbkdf2.state.passphrase = config.variable.state_passphrase;
      method.aes_gcm.state.keys = ref "key_provider.pbkdf2.state";
      state = encrypted;
      plan = encrypted;
    };
  };
}
