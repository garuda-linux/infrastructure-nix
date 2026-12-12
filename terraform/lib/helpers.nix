rec {
  squashOnly =
    attrs:
    {
      allow_merge_commit = false;
      allow_rebase_merge = false;
      delete_branch_on_merge = true;
    }
    // attrs;

  prSquash =
    attrs:
    squashOnly (
      {
        squash_merge_commit_title = "PR_TITLE";
        squash_merge_commit_message = "PR_BODY";
      }
      // attrs
    );

  # No allow_forking: GitHub rejects it when the org forbids forking private repositories.
  private = attrs: attrs // { visibility = "private"; };

  archived = builtins.mapAttrs (_: r: r // { archived = true; });

  # Throws on a name under two levels: `//` would silently keep the last one.
  byLevel =
    field: levels:
    let
      pairs = builtins.concatMap (
        level:
        map (name: {
          inherit name;
          value.${field} = level;
        }) levels.${level}
      ) (builtins.attrNames levels);
      byName = builtins.groupBy (p: p.name) pairs;
      dupes = builtins.filter (n: builtins.length byName.${n} > 1) (builtins.attrNames byName);
    in
    if dupes != [ ] then
      throw "${field}: listed under two levels: ${builtins.concatStringsSep ", " dupes}"
    else
      builtins.listToAttrs pairs;

  grants = byLevel "permission";
  roles = byLevel "role";

  # `users` maps logins to GitLab user ids.
  gitlabMembers =
    users: levels:
    builtins.mapAttrs (login: m: m // { user_id = users.${login}; }) (byLevel "access_level" levels);
}
