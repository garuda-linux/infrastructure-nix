{ lib, tf, ... }:
let
  inherit (lib) mkOption types;
  inherit (tf.options) adopt id keyed;

  # Arguments without an option here are passed to hcloud_storage_box_subaccount as they are.
  subaccount = types.submodule (
    { name, ... }:
    {
      freeformType = tf.freeform;
      options.home_directory = mkOption {
        type = types.str;
        default = "hosts/${name}";
        description = "Chroot of the subaccount, relative to the main account. Its SSH keys go into .ssh/authorized_keys in there.";
      };
    }
  );

  # Arguments without an option here are passed to hcloud_storage_box as they are.
  storageBox = types.submodule {
    freeformType = tf.freeform;
    options = {
      inherit adopt id;
      subaccounts = keyed subaccount "Subaccounts by name, one per host.";
    };
  };
in
{
  options.hetzner.storageBoxes = keyed storageBox "Storage Boxes by resource name. The password comes from storage_box_passwords.<name>.";
}
