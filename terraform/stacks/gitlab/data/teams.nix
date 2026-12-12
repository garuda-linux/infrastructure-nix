{ common, ... }:
{
  gitlab = {
    groups."garuda-linux/teams" = common.group // {
      name = "Teams";
      description = "Who works on what. Each team is shared to the groups and projects it maintains.";
      parent = "garuda-linux";
      visibility_level = "private";
    };

    teams = {
      "garuda-linux/teams/founders" = {
        name = "Founders";
        description = "Founders of Garuda Linux.";
        members = [ "SGSm" ];
      };

      "garuda-linux/teams/core" = {
        name = "Core";
        description = "Core team, maintains all Garuda Linux projects.";
        members = [
          "AnkurAlpha"
          "BluishHumility"
          "FGD-Garuda"
          "PedroHLC"
          "Technetium1"
          "Yorper"
          "dalto.8"
          "f1l0"
          "stefanwimmer128"
        ];
        groups.garuda-linux = "maintainer";
      };

      "garuda-linux/teams/contributors" = {
        name = "Contributors";
        description = "Regular contributors, can push branches and open merge requests in all projects.";
        members = [ "temeraire-cx" ];
        groups.garuda-linux = "developer";
      };

      "garuda-linux/teams/guests" = {
        name = "Guests";
        description = "Former team members and friends, read access to all projects.";
        members = [
          "jonathon"
          "zoeruda"
        ];
        groups.garuda-linux = "reporter";
      };

      "garuda-linux/teams/devops" = {
        name = "DevOps";
        description = "Runs the infrastructure: servers, CI runners, DNS and Terraform setup.";
        members = [
          "JustTNE"
          "dr460nf1r3"
        ];
      };

      "garuda-linux/teams/firedragon" = {
        name = "FireDragon";
        description = "Maintains the FireDragon browser.";
        members = [ "stefanwimmer128" ];
        groups."garuda-linux/firedragon" = "owner";
      };
    };
  };
}
