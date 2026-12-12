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

  buckets = tf.entries (key: key) config.cloudflare.buckets;
  domains = tf.nested (bucket: domain: "${bucket}_${domain}") "domains" config.cloudflare.buckets;
  zoneOf =
    domain: lib.findFirst (z: domain == z || lib.hasSuffix ".${z}" domain) null (lib.attrNames zones);

  # Settings of a bucket reference the bucket resource, so they are created after it.
  bucketRef = e: {
    inherit account_id;
    inherit (e.value) jurisdiction;
    bucket_name = "\${cloudflare_r2_bucket.${tf.name e.key}.name}";
  };
  bucketSettings = field: lib.filterAttrs (_: e: e.value.${field} != null) buckets;
in
{
  imports = [
    ./options.nix
    ./data/garudalinux.com.nix
    ./data/garudalinux.net.nix
    ./data/garudalinux.org.nix
    ./data/r2.nix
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
    {
      assertion = lib.all (e: zoneOf e.k != null) (lib.attrValues domains);
      message = "cloudflare: R2 custom domains outside the zones: ${
        lib.concatMapStringsSep ", " (e: e.k) (lib.filter (e: zoneOf e.k == null) (lib.attrValues domains))
      }.";
    }
  ];

  variable.cloudflare_api_token = tf.secret "Cloudflare user token, limited to the zones. From sops (TF_VAR_cloudflare_api_token).";

  provider.cloudflare.api_token = config.variable.cloudflare_api_token;

  import =
    imports "cloudflare_dns_record" records (e: "${zones.${e.parent}.zone_id}/${e.value.id}")
    ++ imports "cloudflare_ruleset" rulesets (e: "zones/${zones.${e.parent}.zone_id}/${e.value.id}")
    ++ imports "cloudflare_r2_bucket" buckets (e: "${account_id}/${e.key}/${e.value.jurisdiction}");

  resource = {
    cloudflare_r2_bucket = lib.mapAttrs (
      _: e:
      {
        inherit account_id;
        name = e.key;
        inherit (e.value) jurisdiction storage_class;
        lifecycle.prevent_destroy = true;
      }
      // lib.optionalAttrs (e.value.location != null) { inherit (e.value) location; }
    ) buckets;

    cloudflare_r2_bucket_cors = lib.mapAttrs (
      _: e: bucketRef e // { rules = tf.escape e.value.cors; }
    ) (bucketSettings "cors");

    cloudflare_r2_bucket_lifecycle = lib.mapAttrs (
      _: e: bucketRef e // { rules = tf.escape e.value.lifecycle; }
    ) (bucketSettings "lifecycle");

    cloudflare_r2_managed_domain = lib.mapAttrs (_: e: bucketRef e // { enabled = e.value.r2_dev; }) (
      bucketSettings "r2_dev"
    );

    cloudflare_r2_custom_domain = lib.mapAttrs (
      _: e:
      bucketRef {
        key = e.parent;
        value = config.cloudflare.buckets.${e.parent};
      }
      // {
        domain = e.k;
        zone_id = zones.${zoneOf e.k}.zone_id;
        inherit (e.value) enabled;
      }
      // lib.optionalAttrs (e.value.min_tls != null) { inherit (e.value) min_tls; }
    ) domains;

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
