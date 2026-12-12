{ lib, tf, ... }:
let
  inherit (lib) mkOption types;
  inherit (tf.options)
    adopt
    id
    keyed
    withDefault
    ;

  text = withDefault types.str;

  # Arguments without an option here are passed to cloudflare_dns_record as they are.
  record = types.submodule (
    { name, config, ... }:
    let
      words = lib.splitString " " name;
    in
    {
      freeformType = tf.freeform;
      options = {
        inherit adopt id;
        name = text (lib.elemAt words 0);
        type = text (lib.elemAt words 1);
        ttl = withDefault types.int 1;
        proxied = withDefault types.bool false;
        settings = withDefault (types.nullOr tf.freeform) (
          if config.type == "CNAME" then { flatten_cname = false; } else null
        );
      };
    }
  );

  # Arguments without an option here are passed to cloudflare_ruleset as they are.
  ruleset = types.submodule (
    { name, ... }:
    {
      freeformType = tf.freeform;
      options = {
        inherit adopt id;
        phase = text name;
        kind = text "zone";
        name = text "default";
        description = text "";
      };
    }
  );

  zone = types.submodule {
    options = {
      zone_id = mkOption { type = types.str; };

      # Not read by the stack.
      account_id = withDefault (types.nullOr types.str) null;
      records = keyed record ''DNS records keyed "<name> <type>", with a third word where name and type repeat.'';
      rulesets = keyed ruleset "Zone rulesets by phase.";
    };
  };
  names = withDefault (types.listOf types.str) [ ];

  # Permission groups by name, as the dashboard shows them.
  token = types.submodule {
    options = {
      zones = names;
      zone_permissions = names;
      account_permissions = names;
    };
  };
in
{
  options.cloudflare = {
    zones = keyed zone "Cloudflare zones by name.";
    account_id = mkOption { type = types.str; };
    tokens = keyed token "Account API tokens by name, replaced every 60 days.";
  };
}
