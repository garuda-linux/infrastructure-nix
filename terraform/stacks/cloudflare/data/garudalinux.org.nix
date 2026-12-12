let
  aerialis = {
    content = "aerialis.garudalinux.org";
    proxied = true;
  };
  tunnel = {
    content = "00995e3f-e264-455f-bf49-a4eacbf48e9a.cfargotunnel.com";
    proxied = true;
  };
in
{
  cloudflare.zones = {
    "garudalinux.org" = {
      account_id = "1fae6a8cd7a6c4203a7dec6dfa49bbfd";
      records = {
        "_atproto.garudalinux.org TXT" = {
          comment = "Bluesky verification for @garudalinux.org";
          content = "\"did=did:plc:vkmmzruserxsz74d5fp6ab3u\"";
        };
        "_atproto.tne.garudalinux.org TXT" = {
          comment = "Bluesky verification for @tne.garudalinux.org";
          content = "\"did=did:plc:sqtxwvdumkbyt7uo377ooolp\"";
        };
        "_dmarc.garudalinux.org TXT" = {
          content = "v=DMARC1;  p=none; rua=mailto:a30ca0d65efb4cae8fdc80e3934371c2@dmarc-reports.cloudflare.net";
        };
        "aerialis.garudalinux.org A" = {
          content = "157.180.57.100";
        };
        "arch.garudalinux.org CNAME" = {
          content = "public.r2.dev";
          proxied = true;
        };
        "bin.garudalinux.org CNAME" = aerialis;
        "bitwarden.garudalinux.org CNAME" = aerialis;
        "builds.garudalinux.org CNAME" = {
          content = "stormwing.garudalinux.org";
        };
        "cf-builds.garudalinux.org CNAME" = {
          content = "builds.garudalinux.org";
        };
        "ch-mirror.garudalinux.org A" = {
          content = "140.238.219.13";
        };
        "chaotic-backend.garudalinux.org CNAME" = aerialis;
        "cloud-aio.garudalinux.org CNAME" = aerialis;
        "cloud-temp.garudalinux.org CNAME" = aerialis;
        "db.garudalinux.org CNAME" = {
          content = "aerialis.garudalinux.org";
        };
        "ffsync.garudalinux.org CNAME" = {
          content = "aerialis.garudalinux.org";
        };
        "firedragon.garudalinux.org CNAME" = {
          content = "documentation-b9l.pages.dev";
          proxied = true;
        };
        "forum.garudalinux.org CNAME" = aerialis;
        "garudalinux.org CNAME" = aerialis;
        "garudalinux.org MX" = {
          content = "mail.garudalinux.net";
          priority = 10;
        };
        "garudalinux.org TXT" = {
          content = "\"https://keyoxide.org/D245D484F3578CB17FD6DA6B67DB29BFF3C96757\"";
        };
        "garudalinux.org TXT 2" = {
          content = "google-site-verification=n3-Dy92v5aRQc84etxD4noIdAflWRt6ADDFEyEM0pf8";
        };
        "garudalinux.org TXT 3" = {
          content = "keybase-site-verification=AosG5PEJlzwY6ec6glKrIroeA9HuJagRTRRMHrCJqpc";
        };
        "garudalinux.org TXT 4" = {
          content = "v=spf1 mx a -all";
        };
        "hope.garudalinux.org A" = {
          content = "65.108.193.164";
        };
        "hope.garudalinux.org AAAA" = {
          content = "2a01:4f9:1a:95ad::2";
        };
        "image-builder.garudalinux.org CNAME" = {
          content = "hope.garudalinux.org";
          proxied = true;
        };
        "iso.builds.garudalinux.org CNAME" = {
          content = "stormwing.garudalinux.org";
        };
        "librey.garudalinux.org CNAME" = aerialis;
        "lingva.garudalinux.org CNAME" = tunnel;
        "mail._domainkey.garudalinux.org TXT" = {
          content = "\"v=DKIM1; k=rsa; p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDiUCPvD13QrzyPKlRKfZD01s8KOC5uSYjoRTahrJPNvmTd8MXe1rrN9hMFaZnSA/XJlEQqfbzYjgKSn2dAhv22dH/+5lHtYOINaahRAB9sITaxI9RqrwW7dkEDY4rrX9QDBml/NwH0PC7Qtnyg+zDmJ/GSnU1y1hSWQE76f/o7zwIDAQAB\"";
        };
        "mail.garudalinux.org CNAME" = {
          content = "aerialis.garudalinux.org";
        };
        "nix.garudalinux.org CNAME" = {
          content = "garuda-nix-subsystem.pages.dev";
          proxied = true;
        };
        "openqa.garudalinux.org CNAME" = aerialis;
        "r2.garudalinux.org CNAME" = {
          content = "public.r2.dev";
          proxied = true;
        };
        "search.garudalinux.org CNAME" = tunnel;
        "searx.garudalinux.org CNAME" = tunnel;
        "social-video.garudalinux.org CNAME" = {
          content = "social.garudalinux.org";
        };
        "social.garudalinux.org CNAME" = aerialis;
        "start.garudalinux.org CNAME" = {
          content = "garuda-startpage.pages.dev";
          proxied = true;
        };
        "status.garudalinux.org A" = {
          content = "5.45.102.71";
          proxied = true;
        };
        "status.garudalinux.org AAAA" = {
          content = "2a03:4000:6:eef:1436:a6ff:fed3:92ba";
          proxied = true;
        };
        "stormwing.garudalinux.org A" = {
          content = "157.180.57.51";
        };
        "vault.garudalinux.org CNAME" = {
          content = "aerialis.garudalinux.org";
        };
        "wiki.garudalinux.org CNAME" = {
          content = "wiki-astro-bi8.pages.dev";
          proxied = true;
        };
        "www.garudalinux.org CNAME" = aerialis;
      };
      zone_id = "6f322bb0092e2898cb51689e9644ab9d";
    };
  };
}
