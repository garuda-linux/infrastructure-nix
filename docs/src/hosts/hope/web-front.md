# web-front (hope)

This container serves the ISOs of [image-builder](https://gitlab.com/garuda-linux/tools/image-builder) at
[image-builder.garudalinux.org](https://image-builder.garudalinux.org). It mounts `/data/iso/image-builder` of the host
read-only, the directory the `hope-nix-privileged` runner publishes to. hope forwards ports 80 and 443 to it, there is
no Cloudflare tunnel. The staging directories of running pipelines return 404.

## Nix expression

Configuration for the `web-front` container on hope.

```nix
{{#include ../../../../nixos/hosts/hope/web-front.nix}}
```
