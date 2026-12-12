# Subaccounts are named <box>_<subaccount>.
{
  config,
  lib,
  tf,
  ...
}:
let
  boxes = tf.entries (key: key) config.hetzner.storageBoxes;
  subaccounts = tf.nested (box: sub: "${box}_${sub}") "subaccounts" config.hetzner.storageBoxes;
in
{
  imports = [
    ./options.nix
    ./data/storage-boxes.nix
  ];

  variable = {
    hcloud_token = tf.secret "Hetzner Cloud API token of the project with the Storage Box. From sops (TF_VAR_hcloud_token).";
    storage_box_passwords =
      tf.secret "Main account password of every Storage Box, as a JSON object by name. From sops (TF_VAR_storage_box_passwords)."
      // {
        type = "map(string)";
      };
  };

  provider.hcloud.token = config.variable.hcloud_token;

  import = tf.imports { } "hcloud_storage_box" boxes (e: toString e.value.id);

  resource = {
    hcloud_storage_box = lib.mapAttrs (
      _: e:
      tf.body [ "adopt" "id" "subaccounts" ] e.value
      // {
        password = "\${var.storage_box_passwords[\"${e.key}\"]}";
        delete_protection = true;
        lifecycle = {
          prevent_destroy = true;
          # The API cannot change them, so the provider would replace the box and its data.
          ignore_changes = [ "ssh_keys" ];
        };
      }
    ) boxes;

    # Only needed once, to upload the host's SSH key to the subaccount.
    random_password = lib.mapAttrs (_: _: {
      length = 32;
      min_lower = 1;
      min_upper = 1;
      min_numeric = 1;
      min_special = 1;
      override_special = "-_.:#+*";
    }) subaccounts;

    hcloud_storage_box_subaccount = lib.mapAttrs (
      n: e:
      tf.body [ ] e.value
      // {
        name = e.k;
        storage_box_id = "\${hcloud_storage_box.${tf.name e.parent}.id}";
        password = "\${random_password.${n}.result}";
        access_settings = {
          ssh_enabled = true;
          reachable_externally = true;
        }
        // e.value.access_settings or { };
      }
    ) subaccounts;
  };

  output = {
    storage_box_subaccounts.value = lib.mapAttrs' (
      n: e: lib.nameValuePair e.key "\${hcloud_storage_box_subaccount.${n}.username}"
    ) subaccounts;
    storage_box_subaccount_passwords = {
      sensitive = true;
      value = lib.mapAttrs' (n: e: lib.nameValuePair e.key "\${random_password.${n}.result}") subaccounts;
    };
  };
}
