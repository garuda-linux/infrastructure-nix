# Secrets a stack creates, which tf-secrets writes into the sops files of the secrets repository.
{ config, lib, ... }:
{
  options.sops = lib.mkOption {
    type = with lib.types; attrsOf (attrsOf str);
    default = { };
    description = "Values by sops file in secrets/ and slash-separated key, as Terraform expressions.";
  };

  config.output = lib.mkIf (config.sops != { }) {
    sops = {
      value = config.sops;
      sensitive = true;
    };
  };
}
