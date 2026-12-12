{ helpers }: {
  members = helpers.gitlabMembers {
    "dal.delmonico" = 7472981;
    "dalto.8" = 3454069;
    AnkurAlpha = 14428525;
    BluishHumility = 13137580;
    CarsonBurke = 5948212;
    dr460nf1r3 = 5573923;
    electricelephant = 12910715;
    f1l0 = 14376450;
    FGD-Garuda = 9758634;
    glomar_response = 12627321;
    jonathon = 15140;
    JustTNE = 2370061;
    OdiousImp2604 = 8547139;
    PedroHLC = 698279;
    pereirajalex = 103029;
    SGSm = 2948238;
    stefanwimmer128 = 12274845;
    sumantv26 = 7816038;
    Technetium1 = 2409781;
    temeraire-cx = 20097372;
    Yorper = 3640432;
    zoeruda = 8614438;
  };
  group = {
    emails_enabled = true;
    lfs_enabled = true;
    membership_lock = true;
    project_creation_level = "developer";
    request_access_enabled = false;
    require_two_factor_authentication = false;
    share_with_group_lock = false;
    shared_runners_setting = "disabled_and_unoverridable";
    subgroup_creation_level = "maintainer";
    two_factor_grace_period = 48;
    visibility_level = "public";
    wiki_access_level = "enabled";
  };
  project = {
    analytics_access_level = "enabled";
    archived = false;
    auto_cancel_pending_pipelines = "enabled";
    auto_devops_deploy_strategy = "continuous";
    auto_devops_enabled = false;
    autoclose_referenced_issues = true;
    build_git_strategy = "fetch";
    build_timeout = 3600;
    builds_access_level = "enabled";
    ci_default_git_depth = 50;
    ci_forward_deployment_enabled = true;
    ci_pipeline_variables_minimum_override_role = "developer";
    ci_restrict_pipeline_cancellation_role = "developer";
    ci_separated_caches = true;
    container_registry_access_level = "enabled";
    default_branch = "master";
    emails_enabled = true;
    environments_access_level = "enabled";
    feature_flags_access_level = "disabled";
    forking_access_level = "enabled";
    group_runners_enabled = true;
    infrastructure_access_level = "enabled";
    issues_access_level = "enabled";
    keep_latest_artifact = true;
    lfs_enabled = true;
    merge_method = "merge";
    merge_pipelines_enabled = false;
    merge_requests_access_level = "enabled";
    merge_trains_enabled = false;
    model_experiments_access_level = "disabled";
    model_registry_access_level = "disabled";
    monitor_access_level = "disabled";
    only_allow_merge_if_all_discussions_are_resolved = false;
    only_allow_merge_if_pipeline_succeeds = false;
    packages_enabled = true;
    pages_access_level = "enabled";
    external_wiki_url = "https://wiki.garudalinux.org";
    telegram = {
      room = "@garuda_updates";
      notify_only_broken_pipelines = true;
      branches_to_be_notified = "default";
      push_events = true;
      issues_events = true;
      confidential_issues_events = false;
      merge_requests_events = true;
      tag_push_events = true;
      note_events = true;
      confidential_note_events = false;
      pipeline_events = true;
      wiki_page_events = false;
    };
    printing_merge_request_link_enabled = true;
    public_jobs = true;
    push_rules = {
      commit_message_regex = "^(?:(?:build|bump|chore|ci|docs|feat|fix|perf|refactor|release|revert|style|test)(?:\\(\\S+\\))?!?:\\s.+|Revert \".*|Merge .*)$";
      prevent_secrets = true;
    };
    releases_access_level = "enabled";
    remove_source_branch_after_merge = true;
    repository_access_level = "enabled";
    request_access_enabled = false;
    requirements_access_level = "disabled";
    resolve_outdated_diff_discussions = false;
    security_and_compliance_access_level = "private";
    shared_runners_enabled = false;
    snippets_access_level = "enabled";
    squash_option = "default_off";
    visibility_level = "public";
    wiki_access_level = "enabled";
  };
  branch =
    {
      force ? false,
      push ? "maintainer",
      merge ? "maintainer",
    }:
    {
      allow_force_push = force;
      allowed_to_merge = [ { access_level = merge; } ];
      allowed_to_push = [ { access_level = push; } ];
      allowed_to_unprotect = [ ];
      code_owner_approval_required = false;
    };
}
