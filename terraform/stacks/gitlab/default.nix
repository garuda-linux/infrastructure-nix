# Resources are named after the full path.
{
  config,
  helpers,
  lib,
  tf,
  ...
}:
let
  inherit (config.gitlab)
    groups
    projects
    runners
    scheduler
    service_accounts
    teams
    ;

  top = tf.entries (path: path);
  sub = tf.nested (parent: k: "${parent}_${k}");
  group = path: config.resource.gitlab_group.${tf.name path};
  project = path: config.resource.gitlab_project.${tf.name path};

  groupEntries = top groups;
  projectEntries = top projects;
  groupMembers = sub "members" groups;
  projectMembers = sub "members" projects;
  branches = sub "protected_branches" projects;

  # Archived projects reject updates, so the common.nix settings skip them.
  activeWith =
    field:
    lib.filterAttrs (_: e: e.value.${field} != null && !(e.value.archived or false)) projectEntries;

  pushRules = activeWith "push_rules";
  telegram = activeWith "telegram";
  externalWikis = activeWith "external_wiki_url";
  hooks = sub "hooks" projects;
  allowlists = lib.filterAttrs (_: e: e.value.job_token_allowlist != null) projectEntries;
  tags = sub "protected_tags" projects;
  projectTokens = sub "access_tokens" projects;
  variables = sub "variables" projects;
  schedules = sub "schedules" projects;
  accountTokens = sub "tokens" service_accounts;

  root = lib.head (lib.attrNames (lib.filterAttrs (_: g: g.parent == null) groups));
  account = username: config.resource.gitlab_group_service_account.${tf.name username};

  # Named sa_<account>_<path>, apart from the members of the data.
  grants =
    kind:
    lib.concatMapAttrs (
      username: a:
      lib.mapAttrs' (
        path: access_level:
        lib.nameValuePair (tf.name "sa_${username}_${path}") { inherit username path access_level; }
      ) a.${kind}
    ) service_accounts;

  membership =
    field: lookup: members: accounts:
    lib.mapAttrs (_: e: tf.body [ "adopt" ] e.value // { ${field} = lookup e.parent "id"; }) members
    // lib.mapAttrs (_: g: {
      inherit (g) access_level;
      ${field} = lookup g.path "id";
      user_id = account g.username "service_account_id";
    }) accounts;

  rotation_configuration = {
    expiration_days = 90;
    rotate_before_days = 30;
  };

  # "<token>" of the project itself, or "<service account>/<token>".
  tokenOf =
    parent: ref:
    if lib.hasInfix "/" ref then
      "\${gitlab_group_service_account_access_token.${tf.name "${dirOf ref}_${baseNameOf ref}"}.token}"
    else
      "\${gitlab_project_access_token.${tf.name "${parent}_${ref}"}.token}";

  onScheduler = "gitlab.scheduler";

  protection =
    field: e:
    tf.body [ "adopt" ] e.value
    // {
      project = project e.parent "id";
      ${field} = e.k;
    };

  imports = tf.imports { };

  meta = [
    "adopt"
    "id"
    "members"
  ];

  # GitLab rejects updates to an archived project (403), so it must plan no change, not even archive_on_destroy.
  # Only `archived` stays tracked, so un-archiving still works.
  pet =
    body:
    let
      archived = body.archived or false;
    in
    lib.optionalAttrs (!archived) { archive_on_destroy = true; }
    // {
      lifecycle = {
        prevent_destroy = true;
      }
      // lib.optionalAttrs archived {
        ignore_changes = lib.remove "archived" (lib.attrNames body);
      };
    }
    // body;

  common = import ./data/common.nix { inherit helpers; };

  # Named <team>_<path>.
  shares =
    kind:
    lib.concatMapAttrs (
      team: t:
      lib.mapAttrs' (
        path: access:
        lib.nameValuePair (tf.name "${team}_${path}") {
          inherit team path access;
          key = "${team} on ${path}";
        }
      ) t.${kind}
    ) teams;

  groupShares = shares "groups";
  projectShares = shares "projects";

  ancestors =
    path:
    let
      parent = dirOf path;
    in
    lib.optionals (parent != ".") ([ parent ] ++ ancestors parent);

  inheritedOwner =
    path: login:
    lib.any (g: ((groups.${g}.members or { }).${login}.access_level or null) == "owner") (
      ancestors path
    );

  directToo =
    targets: s: lib.any (login: (targets.${s.path}.members or { }) ? ${login}) teams.${s.team}.members;

  bad = what: es: {
    assertion = es == { };
    message = "gitlab: ${what}: ${lib.concatStringsSep ", " (lib.mapAttrsToList (_: e: e.key) es)}";
  };
in
{
  imports = [
    ./options.nix
    ./data/garuda-linux.nix
    ./data/automation.nix
    ./data/hooks.nix
    ./data/runners.nix
    ./data/teams.nix
    ../../../secrets/terraform/gitlab/garuda-linux.nix
  ];

  # Shared with the private data in the secrets repository, which cannot see the let bindings here.
  _module.args = { inherit common; };

  # A share grants at most the member's role in the team group. Inherited owners must stay owner there.
  gitlab.groups = lib.mapAttrs (
    path: t:
    let
      ownerShares = lib.elem "owner" (lib.attrValues t.groups ++ lib.attrValues t.projects);
      owners = if ownerShares then t.members else lib.filter (inheritedOwner path) t.members;
    in
    common.group
    // {
      inherit (t) name description;
      parent = dirOf path;
      visibility_level = "private";
      members = common.members {
        owner = owners;
        maintainer = lib.subtractLists owners t.members;
      };
    }
  ) teams;

  gitlab.service_accounts = lib.mkMerge (
    lib.mapAttrsToList (
      path: t:
      lib.genAttrs t.service_accounts (_: {
        groups.${path} = "maintainer";
      })
    ) teams
  );

  assertions = [
    {
      assertion = groups != { };
      message = "gitlab: no group in `gitlab.groups`. Without resource blocks prevent_destroy protects nothing.";
    }
    (bad "subgroups whose parent is no group of the data" (
      lib.filterAttrs (_: e: e.value.parent != null && !(groups ? ${e.value.parent})) groupEntries
    ))
    (bad "projects whose namespace is no group of the data" (
      lib.filterAttrs (_: e: !(groups ? ${e.value.namespace})) projectEntries
    ))

    # A misspelled path in a module that only adds tokens or schedules would create a new project.
    (bad "projects without a name" (lib.filterAttrs (_: e: !(e.value ? name)) projectEntries))
    (bad "job token allowlists naming no project of the data" (
      lib.filterAttrs (_: e: lib.any (p: !(projects ? ${p})) e.value.job_token_allowlist) allowlists
    ))
    (bad
      "archived projects with tags, tokens, variables, schedules, hooks or an allowlist, which GitLab refuses to change"
      (
        lib.filterAttrs (
          _: e:
          (e.value.archived or false)
          && (
            e.value.job_token_allowlist != null
            || lib.any (f: e.value.${f} != { }) [
              "protected_tags"
              "access_tokens"
              "variables"
              "schedules"
              "hooks"
            ]
          )
        ) projectEntries
      )
    )
    (bad "team shares naming no group or project of the data" (
      lib.filterAttrs (_: s: !(groups ? ${s.path})) groupShares
      // lib.filterAttrs (_: s: !(projects ? ${s.path})) projectShares
    ))
    (bad "team shares of archived projects, which GitLab refuses to change" (
      lib.filterAttrs (_: s: (projects.${s.path} or { }).archived or false) projectShares
    ))
    (bad "team members who are also direct members of the shared group or project" (
      lib.filterAttrs (_: directToo groups) groupShares
      // lib.filterAttrs (_: directToo projects) projectShares
    ))
    {
      assertion = schedules == { } || scheduler != null;
      message = "gitlab: pipeline schedules need `gitlab.scheduler`.";
    }
    (bad "variables without exactly one of token, value and secret" (
      lib.filterAttrs (
        _: e:
        lib.count lib.id [
          (e.value.token != null)
          (e.value.value != null)
          e.value.secret
        ] != 1
      ) variables
    ))
    (bad "runners naming no group of the data" (
      lib.mapAttrs (name: r: { key = "${name} in ${r.group}"; }) (
        lib.filterAttrs (_: r: !(groups ? ${r.group})) runners
      )
    ))
  ];

  # The env file that services.garuda-gitlab-runner reads as authenticationTokenConfigFile.
  sops = lib.mkMerge (
    lib.mapAttrsToList (name: r: {
      "${r.host}.yaml"."gitlab-runner/runners/${name}" = ''
        CI_SERVER_URL=https://gitlab.com
        CI_SERVER_TOKEN=''${gitlab_user_runner.${tf.name name}.token}
      '';
    }) runners
  );

  # Relative to terraform/.build/gitlab, where tf runs tofu.
  data = lib.mkIf (lib.any (e: e.value.secret) (lib.attrValues variables)) {
    sops_file.ci_variables.source_file = "\${path.root}/../../../secrets/terraform-gitlab-ci.yaml";
  };

  variable = {
    gitlab_token = tf.secret "GitLab token of the terraform service account, Owner of the group. From sops (TF_VAR_gitlab_token).";
    telegram_token = tf.secret "Bot token of the Telegram integration. From sops (TF_VAR_telegram_token).";
  };

  provider.gitlab = [
    {
      token = config.variable.gitlab_token;

      # The check reads GET /user, which the fine-grained token has no permission for.
      early_auth_check = false;
    }
  ]
  ++ lib.optional (scheduler != null) {
    alias = "scheduler";
    token = tokenOf "" scheduler;
    early_auth_check = false;
  };

  # For gl-avatars: GitLab only sets an avatar with a token of the account itself.
  output.service_account_tokens = {
    sensitive = true;
    value = lib.concatMapAttrs (
      username: a:
      let
        api = lib.attrNames (lib.filterAttrs (_: t: lib.elem "api" t.scopes) a.tokens);
      in
      lib.optionalAttrs (api != [ ]) { ${username} = tokenOf "" "${username}/${lib.head api}"; }
    ) service_accounts;
  };

  import =
    imports "gitlab_group" groupEntries (e: toString e.value.id)
    ++ imports "gitlab_project" projectEntries (e: toString e.value.id)
    ++ imports "gitlab_group_membership" groupMembers (
      e: "${toString groups.${e.parent}.id}:${toString e.value.user_id}"
    )
    ++ imports "gitlab_project_membership" projectMembers (
      e: "${toString projects.${e.parent}.id}:${toString e.value.user_id}"
    )
    ++ imports "gitlab_branch_protection" branches (e: "${toString projects.${e.parent}.id}:${e.k}")
    ++ imports "gitlab_project_push_rules" pushRules (e: toString e.value.id)
    ++ imports "gitlab_project_job_token_scopes" allowlists (e: toString e.value.id)
    ++ imports "gitlab_tag_protection" tags (e: "${toString projects.${e.parent}.id}:${e.k}")
    ++ imports "gitlab_project_variable" variables (e: "${toString projects.${e.parent}.id}:${e.k}:*")
    ++ imports "gitlab_project_hook" hooks (
      e: "${toString projects.${e.parent}.id}:${toString e.value.id}"
    )
    ++ imports "gitlab_project_integration_telegram" telegram (e: toString e.value.id)
    ++ imports "gitlab_project_integration_external_wiki" externalWikis (e: toString e.value.id)
    ++ tf.imports { provider = onScheduler; } "gitlab_pipeline_schedule" schedules (
      e: "${toString projects.${e.parent}.id}:${toString e.value.id}"
    );

  resource = {
    gitlab_group = lib.mapAttrs (
      _: e:
      pet (
        tf.body (meta ++ [ "parent" ]) e.value
        // lib.optionalAttrs (e.value.parent != null) { parent_id = group e.value.parent "id"; }
      )
    ) groupEntries;

    gitlab_project = lib.mapAttrs (
      _: e:
      pet (
        tf.body (
          meta
          ++ [
            "namespace"
            "protected_branches"
            "push_rules"
            "job_token_allowlist"
            "protected_tags"
            "access_tokens"
            "variables"
            "schedules"
            "hooks"
            "telegram"
            "external_wiki_url"
          ]
        ) e.value
        // {
          namespace_id = group e.value.namespace "id";
        }
      )
    ) projectEntries;

    gitlab_group_membership = membership "group_id" group groupMembers (grants "groups");

    gitlab_project_membership = membership "project" project projectMembers (grants "projects");

    gitlab_group_share_group = lib.mapAttrs (_: s: {
      group_id = group s.path "id";
      share_group_id = group s.team "id";
      group_access = s.access;
    }) groupShares;

    gitlab_project_share_group = lib.mapAttrs (_: s: {
      project = project s.path "id";
      group_id = group s.team "id";
      group_access = s.access;
    }) projectShares;

    gitlab_branch_protection = lib.mapAttrs (_: protection "branch") branches;

    gitlab_tag_protection = lib.mapAttrs (_: protection "tag") tags;

    gitlab_project_hook = lib.mapAttrs (
      _: e: tf.body [ "adopt" "id" ] e.value // { project = project e.parent "id"; }
    ) hooks;

    gitlab_project_integration_telegram = lib.mapAttrs (
      _: e:
      e.value.telegram
      // {
        project = project e.key "id";
        token = config.variable.telegram_token;
      }
    ) telegram;

    gitlab_project_integration_external_wiki = lib.mapAttrs (_: e: {
      project = project e.key "id";
      inherit (e.value) external_wiki_url;
    }) externalWikis;

    gitlab_project_push_rules = lib.mapAttrs (
      _: e: e.value.push_rules // { project = project e.key "id"; }
    ) pushRules;

    gitlab_project_job_token_scopes = lib.mapAttrs (_: e: {
      project = project e.key "id";
      enabled = true;
      target_project_ids = map (p: project p "id") e.value.job_token_allowlist;
    }) allowlists;

    gitlab_project_access_token = lib.mapAttrs (_: e: {
      inherit (e.value) scopes access_level description;
      inherit rotation_configuration;
      project = project e.parent "id";
      name = e.k;
    }) projectTokens;

    gitlab_project_variable = lib.mapAttrs (
      _: e:
      tf.body [ "adopt" "token" "value" "secret" ] e.value
      // {
        project = project e.parent "id";
        key = e.k;
        value =
          if e.value.token != null then
            tokenOf e.parent e.value.token
          else if e.value.secret then
            "\${data.sops_file.ci_variables.data[\"${e.parent}.${e.k}\"]}"
          else
            tf.escape e.value.value;
      }
    ) variables;

    gitlab_group_service_account = lib.mapAttrs' (
      username: a:
      lib.nameValuePair (tf.name username) {
        inherit username;
        inherit (a) name email;
        group = group root "id";
      }
    ) service_accounts;

    gitlab_group_service_account_access_token = lib.mapAttrs (_: e: {
      inherit (e.value) scopes description;
      inherit rotation_configuration;
      group = group root "id";
      user_id = account e.parent "service_account_id";
      name = e.k;
    }) accountTokens;

    gitlab_user_runner = lib.mapAttrs' (
      name: r:
      lib.nameValuePair (tf.name name) {
        runner_type = "group_type";
        group_id = group r.group "id";
        description = name;
        tag_list = r.tags;
        inherit (r) untagged;
        access_level = if r.protected then "ref_protected" else "not_protected";
      }
    ) runners;

    # Created with the token of `gitlab.scheduler`, so they belong to its service account.
    gitlab_pipeline_schedule = lib.mapAttrs (
      _: e:
      tf.body [ "adopt" "id" ] e.value
      // {
        project = project e.parent "id";
        description = e.k;
        take_ownership = true;
        provider = onScheduler;

        # The scheduler reaches the project through a team share, so the schedule must be deleted before the share.
        depends_on = map (n: "gitlab_project_share_group.${n}") (
          lib.attrNames (lib.filterAttrs (_: s: s.path == e.parent) projectShares)
        );
      }
    ) schedules;
  };
}
