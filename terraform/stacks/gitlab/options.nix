{ lib, tf, ... }:
let
  inherit (lib) mkOption types;
  inherit (tf.options)
    adopt
    id
    keyed
    withDefault
    ;

  members = keyed (types.submodule {
    freeformType = tf.freeform;
    options = {
      inherit adopt;
      user_id = mkOption { type = types.int; };
      access_level = mkOption {
        type = types.enum (
          [
            "no one"
            "minimal"
          ]
          ++ levels
        );
      };
    };
  }) "Direct members by login.";

  levels = [
    "guest"
    "planner"
    "reporter"
    "developer"
    "maintainer"
    "owner"
  ];

  level = types.enum levels;

  # Replaced 30 days before it expires, by the first apply in that window.
  token = types.submodule {
    options = {
      scopes = mkOption { type = types.listOf types.str; };
      access_level = withDefault level "maintainer";
      description = withDefault types.str "";
    };
  };

  variable = types.submodule {
    freeformType = tf.freeform;
    options = {
      inherit adopt;

      # An access token of the same project, or "<service account>/<token>".
      token = withDefault (types.nullOr types.str) null;
      # A literal value. infra-nix is public, so only for values that are not secret.
      value = withDefault (types.nullOr types.str) null;
      # The value is <project>.<key> in secrets/terraform-gitlab-ci.yaml.
      secret = withDefault types.bool false;

      masked = withDefault types.bool true;
      protected = withDefault types.bool true;
      hidden = withDefault types.bool false;
      raw = withDefault types.bool true;
    };
  };

  serviceAccount = types.submodule {
    options = {
      name = mkOption { type = types.str; };

      # GitLab generates a noreply address when null. A custom one needs confirmation unless its domain is verified.
      email = withDefault (types.nullOr types.str) null;

      groups = withDefault (types.attrsOf level) { };
      projects = withDefault (types.attrsOf level) { };
      tokens = keyed token "Access tokens of the service account by name.";
    };
  };

  runner = types.submodule {
    options = {
      # The host whose sops file receives the token, at gitlab-runner/runners/<name>.
      host = mkOption { type = types.str; };

      group = mkOption { type = types.str; };
      tags = withDefault (types.listOf types.str) [ ];
      untagged = withDefault types.bool false;

      protected = withDefault types.bool false;
    };
  };

  team = types.submodule {
    options = {
      name = mkOption { type = types.str; };
      description = mkOption { type = types.str; };
      members = withDefault (types.listOf types.str) [ ];

      # Usernames of service accounts of the data, members of the team group as maintainer.
      service_accounts = withDefault (types.listOf types.str) [ ];

      # The highest role the members get in each shared group or project, by full path.
      groups = withDefault (types.attrsOf level) { };
      projects = withDefault (types.attrsOf level) { };
    };
  };

  protection = types.submodule {
    freeformType = tf.freeform;
    options = { inherit adopt; };
  };

  adoptable = types.submodule {
    freeformType = tf.freeform;
    options = { inherit adopt id; };
  };

  # Arguments without an option here are passed to gitlab_group as they are.
  group = types.submodule (
    { name, ... }:
    {
      freeformType = tf.freeform;
      options = {
        inherit adopt id members;
        path = withDefault types.str (baseNameOf name);

        # The full path of the parent group, for a subgroup.
        parent = withDefault (types.nullOr types.str) null;
      };
    }
  );

  # Arguments without an option here are passed to gitlab_project as they are.
  project = types.submodule (
    { name, ... }:
    {
      freeformType = tf.freeform;
      options = {
        inherit adopt id members;
        path = withDefault types.str (baseNameOf name);

        # The full path of the group the project is in.
        namespace = withDefault types.str (dirOf name);
        protected_branches = keyed protection "gitlab_branch_protection arguments by branch.";
        push_rules = withDefault (types.nullOr tf.freeform) null;

        # Full paths of the projects whose CI job tokens may access this project.
        job_token_allowlist = withDefault (types.nullOr (types.listOf types.str)) null;
        protected_tags = keyed protection "gitlab_tag_protection arguments by tag pattern.";
        access_tokens = keyed token "Project access tokens by name.";
        variables = keyed variable "CI/CD variables by key.";
        schedules = keyed adoptable "Pipeline schedules by description, owned by the scheduler service account.";
        hooks = keyed adoptable "gitlab_project_hook arguments by name.";

        # gitlab_project_integration_telegram arguments, without the bot token.
        telegram = withDefault (types.nullOr tf.freeform) null;
        external_wiki_url = withDefault (types.nullOr types.str) null;
      };
    }
  );
in
{
  options.gitlab = {
    groups = keyed group "GitLab groups by full path.";
    projects = keyed project "GitLab projects by full path.";
    teams = keyed team "Team groups by full path, shared to the groups and projects they work on.";
    service_accounts = keyed serviceAccount "Service accounts of the top-level group by username.";
    runners = keyed runner "Group runners by name. Their tokens go to secrets/<host>.yaml through tf-secrets.";

    # "<service account>/<token>" that creates and owns the pipeline schedules.
    scheduler = withDefault (types.nullOr types.str) null;
  };
}
