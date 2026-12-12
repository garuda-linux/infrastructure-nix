# Resources are named <org>_<key>, on the provider alias github.<org>.
{
  config,
  lib,
  tf,
  ...
}:
let
  inherit (config.github) orgs;

  view =
    org: cfg:
    let
      top = tf.entries (key: "${alias}_${key}");
      sub = tf.nested (parent: k: "${alias}_${parent}_${k}");
      alias = tf.name org;
      provider = "github.${alias}";

      # GitHub keeps archived repositories read-only, so their branches stay unmanaged.
      active = lib.filterAttrs (_: r: !r.archived) cfg.repositories;
    in
    {
      inherit
        org
        cfg
        alias
        provider
        ;
      on = body: body // { inherit provider; };
      imports = tf.imports { inherit provider; };
      team = slug: config.resource.github_team.${tf.name "${alias}_${slug}"};
      repo = name: config.resource.github_repository.${tf.name "${alias}_${name}"};

      members = top cfg.members;
      teams = top cfg.teams;
      repos = top cfg.repositories;
      teamMembers = sub "members" cfg.teams;
      teamRepos = sub "repositories" cfg.teams;
      branchDefaults = top (lib.filterAttrs (_: r: r.default_branch != null) active);
      branchProtections = sub "branch_protections" active;
    };

  perOrg = f: lib.mkMerge (lib.mapAttrsToList (org: cfg: f (view org cfg)) orgs);

  none = org: what: bad: {
    assertion = bad == { };
    message = "${org}: ${what}: ${lib.concatStringsSep ", " (lib.mapAttrsToList (_: e: e.key) bad)}";
  };
in
{
  imports = [
    ./options.nix
    ./data/garuda-linux.nix
    ../../../secrets/terraform/github/garuda-linux.nix
  ];

  assertions = lib.mkMerge [
    [
      {
        assertion = orgs != { };
        message = "github: no org in `github.orgs`. Without resource blocks prevent_destroy protects nothing.";
      }
    ]
    (perOrg (o: [
      (none o.org "team members who are no org members (GitHub would invite them)" (
        lib.filterAttrs (_: e: !(o.cfg.members ? ${e.k})) o.teamMembers
      ))
      (none o.org "team repositories missing from repositories" (
        lib.filterAttrs (_: e: !(o.cfg.repositories ? ${e.k})) o.teamRepos
      ))
      (none o.org "allow_forking on non-private repositories (GitHub rejects it)" (
        lib.filterAttrs (
          _: e: e.value.allow_forking or null != null && e.value.visibility != "private"
        ) o.repos
      ))
      {
        # One wrong edit must not leave an org without an owner.
        assertion =
          o.cfg.members == { } || lib.count (m: m.role == "admin") (lib.attrValues o.cfg.members) >= 2;
        message = "${o.org}: fewer than 2 org members with role admin.";
      }
    ]))
  ];

  # A fine-grained token covers one org only.
  variable = perOrg (o: {
    "github_token_${o.alias}" =
      tf.secret "Fine-grained PAT for ${o.org}. From sops (TF_VAR_github_token_${o.alias}).";
  });

  provider.github = perOrg (o: [
    {
      inherit (o) alias;
      owner = o.org;
      token = config.variable."github_token_${o.alias}";
    }
  ]);

  import = perOrg (
    o:
    lib.optional (o.cfg.settings != null && o.cfg.id != null) {
      to = "github_organization_settings.${o.alias}";
      id = toString o.cfg.id;
      inherit (o) provider;
    }
    ++ o.imports "github_membership" o.members (e: "${o.org}:${e.key}")
    ++ o.imports "github_team" o.teams (e: toString e.value.id)
    ++ o.imports "github_team_membership" o.teamMembers (
      e: "${toString o.cfg.teams.${e.parent}.id}:${e.k}"
    )
    ++ o.imports "github_team_repository" o.teamRepos (
      e: "${toString o.cfg.teams.${e.parent}.id}:${e.k}"
    )
    ++ o.imports "github_repository" o.repos (e: e.key)
    ++ o.imports "github_branch_default" o.branchDefaults (e: e.key)
    ++ o.imports "github_branch_protection" o.branchProtections (e: "${e.parent}:${e.k}")
  );

  resource = {
    github_organization_settings = perOrg (
      o:
      lib.optionalAttrs (o.cfg.settings != null) {
        ${o.alias} = o.on (tf.escape o.cfg.settings);
      }
    );

    github_membership = perOrg (
      o:
      lib.mapAttrs (
        _: e:
        o.on {
          username = e.key;
          inherit (e.value) role;
        }
      ) o.members
    );

    github_team = perOrg (
      o:
      lib.mapAttrs (
        _: e:
        o.on (
          tf.body [ "adopt" "id" "members" "repositories" ] e.value
          // {
            lifecycle.prevent_destroy = true;
          }
        )
      ) o.teams
    );

    github_team_membership = perOrg (
      o:
      lib.mapAttrs (
        _: e:
        o.on {
          team_id = o.team e.parent "id";
          username = e.k;
          inherit (e.value) role;
        }
      ) o.teamMembers
    );

    github_team_repository = perOrg (
      o:
      lib.mapAttrs (
        _: e:
        o.on {
          team_id = o.team e.parent "id";
          repository = o.repo e.k "name";
          inherit (e.value) permission;
        }
      ) o.teamRepos
    );

    github_repository = perOrg (
      o:
      lib.mapAttrs (
        _: e:
        o.on (
          tf.body [ "adopt" "default_branch" "branch_protections" ] e.value
          // {
            name = e.key;
            archive_on_destroy = true;
            lifecycle = {
              prevent_destroy = true;

              # GitHub only uses the template when it creates the repository.
              ignore_changes = [ "template" ];
            };
          }
        )
      ) o.repos
    );

    github_branch_default = perOrg (
      o:
      lib.mapAttrs (
        _: e:
        o.on {
          repository = o.repo e.key "name";
          branch = tf.escape e.value.default_branch;
        }
      ) o.branchDefaults
    );

    github_branch_protection = perOrg (
      o:
      lib.mapAttrs (
        _: e:
        o.on (
          tf.body [ "adopt" ] e.value
          // {
            repository_id = o.repo e.parent "node_id";
            pattern = e.k;
          }
        )
      ) o.branchProtections
    );
  };
}
