let
  # Transifex creates these hooks itself, one per connected project.
  integrations = {
    "garuda-linux/applications/garuda-setup-assistant" = "27751c01-557c-45d4-bd46-7bd595b9581e";
    "garuda-linux/applications/garuda-system-maintenance" = "1c52a61c-9803-4335-933e-b8af2887b318";
    "garuda-linux/applications/snapper-tools" = "ee5fdd8e-af06-4c27-b98f-80ca1b6716cd";
    "garuda-linux/applications/toolbox" = "1a14c638-7088-4d2e-ab5b-d89a6ecd8c40";
    "garuda-linux/website/startpage-v2" = "120709db-cc79-4078-8298-34db9f231476";
    "garuda-linux/website/wiki-astro" = "77444f3f-c77f-4b2b-86fc-24aae28e9a1e";
  };
in
{
  gitlab.projects = builtins.mapAttrs (_: integration: {
    hooks.transifex = {
      url = "https://gitlab.apps.transifex.com/api/gitlab_webhooks/?integration_id=${integration}";
      push_events = true;
      merge_requests_events = true;
      enable_ssl_verification = true;
    };
  }) integrations;

  gitlab.teams."garuda-linux/teams/transifex" = {
    name = "Transifex";
    description = "Transifex service account, syncs translations of the connected projects.";
    service_accounts = [ "garuda-linux-transifex" ];
    projects = builtins.mapAttrs (_: _: "maintainer") integrations;
  };

  gitlab.service_accounts.garuda-linux-transifex = {
    name = "Transifex";
    groups.garuda-linux = "developer";
    tokens.transifex = {
      description = "Transifex GitLab integration";
      scopes = [ "api" ];
    };
  };
}
