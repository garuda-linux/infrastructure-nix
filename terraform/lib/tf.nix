{ lib }:
rec {
  # Strings in Terraform JSON are templates.
  escape =
    v:
    if lib.isString v then
      lib.replaceStrings [ "\${" "%{" ] [ "$\${" "%%{" ] v
    else if lib.isList v then
      map escape v
    else if lib.isAttrs v then
      lib.mapAttrs (_: escape) v
    else
      v;

  # A resource name: every character outside [A-Za-z0-9_] becomes "_".
  name =
    s:
    let
      n = lib.stringAsChars (c: if builtins.match "[A-Za-z0-9_]" c != null then c else "_") s;
    in
    if builtins.match "[0-9].*" n != null then "_${n}" else n;

  # Keyed by resource name. Throws when two items get one name.
  collect =
    items:
    let
      dupes = lib.filter (group: lib.length group > 1) (lib.attrValues (lib.groupBy (i: i.name) items));
    in
    lib.throwIf (dupes != [ ]) "keys with one resource name: ${
      lib.concatMapStringsSep ", " (lib.concatMapStringsSep " and " (i: i.key)) dupes
    }" (lib.listToAttrs (map (i: lib.nameValuePair i.name (removeAttrs i [ "name" ])) items));

  # { <key> = value; } as { <resource name> = { key, value }; }, named after `toName key`.
  entries =
    toName: attrs:
    collect (
      lib.mapAttrsToList (key: value: {
        inherit key value;
        name = name (toName key);
      }) attrs
    );

  # The entries of `field` of every parent as { <resource name> = { key, parent, k, value }; },
  # keyed "<parent>/<k>" and named after `toName parent k`.
  nested =
    toName: field: parents:
    collect (
      lib.concatLists (
        lib.mapAttrsToList (
          parent: p:
          lib.mapAttrsToList (k: value: {
            key = "${parent}/${k}";
            inherit parent k value;
            name = name (toName parent k);
          }) p.${field}
        ) parents
      )
    );

  # The arguments of an entry: escaped, without the fields in `skip`.
  body = skip: value: escape (removeAttrs value skip);

  # An import block for every entry with `adopt = true`. `extra` carries the provider alias.
  imports =
    extra: type: es: id:
    lib.mapAttrsToList (
      n: e:
      {
        to = "${type}.${n}";
        id = id e;
      }
      // extra
    ) (lib.filterAttrs (_: e: e.value.adopt) es);

  secret = description: {
    inherit description;
    type = "string";
    sensitive = true;
  };

  freeform = lib.types.attrsOf lib.types.anything;

  options = {
    withDefault = type: default: lib.mkOption { inherit type default; };
    keyed =
      type: description:
      lib.mkOption {
        type = lib.types.attrsOf type;
        default = { };
        inherit description;
      };
    adopt = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Render an import block, to take an existing object into the state.";
    };
    id = lib.mkOption {
      type = lib.types.nullOr (lib.types.either lib.types.int lib.types.str);
      default = null;
      description = "The provider's id of the object, read by the import blocks.";
    };
  };
}
