let
  # Transifex creates these hooks itself, one per connected project.
  transifex = integration: {
    hooks.transifex = {
      url = "https://gitlab.apps.transifex.com/api/gitlab_webhooks/?integration_id=${integration}";
      push_events = true;
      merge_requests_events = true;
      enable_ssl_verification = true;
    };
  };
in
{
  gitlab.projects = {
    "garuda-linux/applications/garuda-setup-assistant" =
      transifex "24f6a53b-0997-4ee6-a8e4-043955c54511";
    "garuda-linux/applications/garuda-system-maintenance" =
      transifex "197e7e34-58a0-4a94-97e7-118e09608843";
    "garuda-linux/applications/snapper-tools" = transifex "b077db3b-cb98-438d-aeb5-131e04fc1386";
    "garuda-linux/applications/toolbox" = transifex "1ec8b758-c0f0-4482-83e0-38bb160281e7";
    "garuda-linux/website/startpage-v2" = transifex "5915ca03-95b7-4635-b789-4aba90ec15ab";
    "garuda-linux/website/wiki-astro" = transifex "17217efa-9733-4757-b887-60c825aca9db";
  };
}
