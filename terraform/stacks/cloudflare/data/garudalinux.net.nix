let
  tunnel = {
    content = "00995e3f-e264-455f-bf49-a4eacbf48e9a.cfargotunnel.com";
    proxied = true;
  };
in
{
  cloudflare.zones = {
    "garudalinux.net" = {
      account_id = "1fae6a8cd7a6c4203a7dec6dfa49bbfd";
      records = {
        "alertmanager.garudalinux.net CNAME" = tunnel;
        "docs.garudalinux.net CNAME" = {
          content = "infrastructure-nix.pages.dev";
          proxied = true;
        };
        "dragoneye.garudalinux.net CNAME" = tunnel;
        "garudalinux.net CNAME" = {
          content = "garudalinux.org";
          proxied = true;
        };
        "garudalinux.net TXT" = {
          content = "\"v=spf1 -all\"";
        };
        "grafana.garudalinux.net CNAME" = tunnel;
        "loki.garudalinux.net CNAME" = tunnel;
        "mail.garudalinux.net A" = {
          content = "157.180.57.100";
        };
        "n8n-webhooks.garudalinux.net CNAME" = {
          content = "mail.garudalinux.net";
          proxied = true;
        };
        "n8n.garudalinux.net CNAME" = tunnel;
        "pgadmin.garudalinux.net CNAME" = tunnel;
        "prometheus.garudalinux.net CNAME" = tunnel;
        "syncthing-build.garudalinux.net CNAME" = {
          content = "951d97c6-d3fa-4f64-a7a0-fdcd748a962d.cfargotunnel.com";
          proxied = true;
        };
        "www.garudalinux.net CNAME" = {
          content = "garudalinux.org";
          proxied = true;
        };
      };
      zone_id = "c864ac54d56f8e9a1daf00c0a0d1a8a4";
    };
  };
}
