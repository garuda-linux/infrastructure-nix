{ lib, tf, ... }:
let
  inherit (lib) mkOption types;
  inherit (tf.options)
    adopt
    id
    keyed
    withDefault
    ;

  flag = withDefault types.bool;
  oneOf = values: withDefault (types.enum values);

  member =
    roles:
    types.submodule {
      options = {
        inherit adopt;
        role = mkOption { type = types.enum roles; };
      };
    };

  # The defaults are the majority values of the chaotic-aur and chaotic-cx orgs.
  # Arguments without an option here are passed to github_repository as they are.
  repository = types.submodule {
    freeformType = tf.freeform;
    options = {
      inherit adopt;
      visibility = oneOf [ "public" "private" "internal" ] "public";
      archived = flag false;
      is_template = flag false;
      has_issues = flag true;
      has_wiki = flag false;
      has_projects = flag false;
      has_discussions = flag false;
      allow_merge_commit = flag true;
      allow_squash_merge = flag true;
      allow_rebase_merge = flag true;
      allow_auto_merge = flag false;
      allow_update_branch = flag false;
      delete_branch_on_merge = flag false;
      web_commit_signoff_required = flag false;
      merge_commit_title = oneOf [ "PR_TITLE" "MERGE_MESSAGE" ] "MERGE_MESSAGE";
      merge_commit_message = oneOf [ "PR_TITLE" "PR_BODY" "BLANK" ] "PR_TITLE";
      squash_merge_commit_title = oneOf [ "PR_TITLE" "COMMIT_OR_PR_TITLE" ] "COMMIT_OR_PR_TITLE";
      squash_merge_commit_message = oneOf [ "PR_BODY" "COMMIT_MESSAGES" "BLANK" ] "COMMIT_MESSAGES";

      # null for an empty repository, which has no branch.
      default_branch = withDefault (types.nullOr types.str) "main";
      branch_protections = keyed (types.submodule {
        freeformType = tf.freeform;
        options = { inherit adopt; };
      }) "github_branch_protection arguments by branch pattern. Not managed on archived repositories.";
    };
  };

  team = types.submodule {
    options = {
      inherit adopt id;
      name = mkOption { type = types.str; };
      description = withDefault (types.nullOr types.str) null;
      parent_team_id = withDefault (types.nullOr types.int) null;
      privacy = oneOf [ "closed" "secret" ] "closed";
      notification_setting = oneOf [
        "notifications_enabled"
        "notifications_disabled"
      ] "notifications_enabled";
      members = keyed (member [
        "maintainer"
        "member"
      ]) "Team members by login.";
      repositories = keyed (types.submodule {
        options = {
          inherit adopt;
          permission = mkOption {
            type = types.enum [
              "pull"
              "triage"
              "push"
              "maintain"
              "admin"
            ];
          };
        };
      }) "Team access by repository name.";
    };
  };

  org = types.submodule {
    options = {
      inherit id;

      # github_organization_settings arguments. An org `id` next to them adopts the settings.
      settings = withDefault (types.nullOr tf.freeform) null;
      members = keyed (member [
        "admin"
        "member"
      ]) "Org members by login.";
      teams = keyed team "Teams by slug.";
      repositories = keyed repository "Repositories by name.";
    };
  };
in
{
  options.github.orgs = keyed org "GitHub organisations by login, each on the provider alias github.<login>.";
}
