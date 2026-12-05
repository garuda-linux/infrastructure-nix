{
  garuda-lib,
  sources,
  ...
}:
let
  webFront = garuda-lib.mkWebFront {
    host = "hope";
    cloudflared = false;
    inherit vhosts;
  };

  vhosts = {
    "image-builder.garudalinux.org" = {
      addSSL = true;
      http3 = true;
      quic = true;
      useACMEHost = "garudalinux.org";
      root = "/srv/http";
      extraConfig = ''
        autoindex on;
        autoindex_format xml;
        xslt_string_param path $uri;
        xslt_string_param hostname "Garuda Linux image-builder";
      '';
      locations."/".extraConfig = ''
        xslt_stylesheet "${garuda-lib.xslt_style}";
        if ($arg_sourceforge) {
          rewrite ^/(.*)$ https://sourceforge.net/projects/garuda-linux/files/image-builder/$1? permanent;
        }
        if ($arg_r2) {
          set $args "";
          rewrite ^/(.*)$ https://r2.garudalinux.org/iso/image-builder/$1?r2request permanent;
        }
      '';
      # Unpublished ISOs of running pipelines
      locations."~ ^/[^/]+/staging(/|$)".return = "404";
    };
    "_" = garuda-lib.mkCatchAllVhost { };
  };
in
{
  imports = sources.defaultModules ++ [ ../../modules ];

  inherit (webFront)
    garuda
    networking
    services
    sops
    systemd
    ;

  system.stateVersion = "26.11";
}
