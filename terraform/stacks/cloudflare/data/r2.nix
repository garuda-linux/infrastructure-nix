let
  defaultLifecycle = [
    {
      id = "Default Multipart Abort Rule";
      enabled = true;
      conditions.prefix = "";
      abort_multipart_uploads_transition.condition = {
        type = "Age";
        max_age = 604800;
      };
    }
  ];
in
{
  cloudflare.buckets = {
    # Arch Linux and Chaotic-AUR mirror, and the ISO uploads of garuda-tools.
    mirror = {
      lifecycle = defaultLifecycle;
      r2_dev = false;

      domains = {
        "arch.garudalinux.org".min_tls = "1.0";
        "r2.garudalinux.org" = { };
      };
    };

    # Terraform state of the Chaotic-AUR infrastructure.
    tfstate-chaotic = {
      lifecycle = defaultLifecycle;
      r2_dev = false;
    };
  };
}
