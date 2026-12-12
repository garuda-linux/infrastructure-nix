{
  cloudflare.zones = {
    "garudalinux.com" = {
      account_id = "1fae6a8cd7a6c4203a7dec6dfa49bbfd";
      records = {
        "garudalinux.com CNAME" = {
          content = "garudalinux.org";
          proxied = true;
        };
        "garudalinux.com TXT" = {
          content = "\"v=spf1 -all\"";
        };
        "www.garudalinux.com CNAME" = {
          content = "garudalinux.org";
          proxied = true;
        };
      };
      zone_id = "0461ba89c45bf86c5359d38f3c64e2c3";
    };
  };
}
