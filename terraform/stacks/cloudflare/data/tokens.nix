{ config, ... }:
let
  zones = builtins.attrNames config.cloudflare.zones;
  account = config.cloudflare.account_id;
  token = name: attr: "\${cloudflare_account_token.${name}.${attr}}";
in
{
  cloudflare.account_id = "1fae6a8cd7a6c4203a7dec6dfa49bbfd";

  cloudflare.tokens = {
    acme = {
      inherit zones;
      zone_permissions = [
        "Zone Read"
        "DNS Write"
      ];
    };
    cache_purge = {
      zones = [ "garudalinux.org" ];
      zone_permissions = [ "Cache Purge" ];
    };
    exporter = {
      inherit zones;
      zone_permissions = [
        "Zone Read"
        "Analytics Read"
      ];
      account_permissions = [
        "Account Analytics Read"
        "Account Settings Read"
      ];
    };

    # Account-wide, because the ISO uploads of garuda-tools may write to other buckets than mirror.
    r2.account_permissions = [ "Workers R2 Storage Write" ];
  };

  sops = {
    "common.yaml"."cloudflare/acme_env" = ''
      CLOUDFLARE_DNS_API_TOKEN=${token "acme" "value"}
    '';
    "aerialis.yaml"."cloudflare/exporter_api_token" = token "exporter" "value";
    "stormwing.yaml" = {
      "cloudflare/cache_purge_env" = ''
        CF_CACHE_API_TOKEN=${token "cache_purge" "value"}
        CF_ZONE_GARUDALINUX_ORG=${config.cloudflare.zones."garudalinux.org".zone_id}
      '';

      # R2's S3 key is the token id, its secret the SHA-256 of the token value.
      "cloudflare/r2_rclone" = ''
        [r2]
        type = s3
        provider = Cloudflare
        access_key_id = ${token "r2" "id"}
        secret_access_key = ''${sha256(cloudflare_account_token.r2.value)}
        endpoint = https://${account}.r2.cloudflarestorage.com
        no_check_bucket = true
      '';
    };
  };
}
