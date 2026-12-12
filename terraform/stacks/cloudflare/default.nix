# Records are named after their key, rulesets <zone>_<phase>.
{
  config,
  lib,
  tf,
  ...
}:
let
  inherit (config.cloudflare) account_id tokens zones;

  records = tf.nested (_: key: key) "records" zones;
  rulesets = tf.nested (zone: phase: "${zone}_${phase}") "rulesets" zones;

  imports = tf.imports { };
  render = e: tf.body [ "adopt" "id" ] e.value // { inherit (zones.${e.parent}) zone_id; };

  groups = "data.cloudflare_account_api_token_permission_groups_list";

  # one() fails the plan when a name matches no permission group or several.
  permission = scope: name: {
    id = "\${one([for g in ${groups}.${scope}.result : g.id if g.name == \"${name}\"])}";
  };
  policy =
    scope: names: resources:
    lib.optional (names != [ ]) {
      effect = "allow";
      permission_groups = map (permission scope) names;
      resources = builtins.toJSON resources;
    };
  rotation = name: "time_rotating.${tf.name name}";
in
{
  imports = [
    ./options.nix
    ./data/garudalinux.com.nix
    ./data/garudalinux.net.nix
    ./data/garudalinux.org.nix
    ./data/tokens.nix
    ../../../secrets/terraform/cloudflare/garudalinux.com.nix
    ../../../secrets/terraform/cloudflare/garudalinux.net.nix
    ../../../secrets/terraform/cloudflare/garudalinux.org.nix
  ];

  assertions = [
    {
      assertion = zones != { };
      message = "cloudflare: no zone in `cloudflare.zones`.";
    }
  ];

  variable.cloudflare_api_token = tf.secret "Cloudflare user token, limited to the zones. From sops (TF_VAR_cloudflare_api_token).";

  provider.cloudflare.api_token = config.variable.cloudflare_api_token;

  import =
    imports "cloudflare_dns_record" records (e: "${zones.${e.parent}.zone_id}/${e.value.id}")
    ++ imports "cloudflare_ruleset" rulesets (e: "zones/${zones.${e.parent}.zone_id}/${e.value.id}");

  resource = {
    cloudflare_dns_record = lib.mapAttrs (_: render) records;
    cloudflare_ruleset = lib.mapAttrs (_: render) rulesets;

    time_rotating = lib.mapAttrs' (
      name: _: lib.nameValuePair (tf.name name) { rotation_days = 60; }
    ) tokens;

    # Replaced after 60 days, valid for 90, so any apply in between hands out a new token in time.
    cloudflare_account_token = lib.mapAttrs' (
      name: t:
      lib.nameValuePair (tf.name name) {
        inherit account_id name;
        policies =
          policy "zone" t.zone_permissions (
            lib.listToAttrs (
              map (z: lib.nameValuePair "com.cloudflare.api.account.zone.${zones.${z}.zone_id}" "*") t.zones
            )
          )
          ++ policy "account" t.account_permissions { "com.cloudflare.api.account.${account_id}" = "*"; };
        expires_on = "\${timeadd(${rotation name}.rotation_rfc3339, \"720h\")}";
        lifecycle = {
          create_before_destroy = true;
          replace_triggered_by = [ (rotation name) ];
        };
      }
    ) tokens;
  };

  data.cloudflare_account_api_token_permission_groups_list = lib.mkIf (tokens != { }) {
    zone = {
      inherit account_id;
      scope = "com.cloudflare.api.account.zone";
    };
    account = {
      inherit account_id;
      scope = "com.cloudflare.api.account";
    };
  };
}
