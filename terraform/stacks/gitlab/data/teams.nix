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
      "garuda-linux/teams/founders".members = [ "SGSm" ];
      "garuda-linux/teams/core" = {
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
        members = [ "temeraire-cx" ];
        groups.garuda-linux = "developer";
      };
      "garuda-linux/teams/guests" = {
        members = [
          "jonathon"
          "zoeruda"
        ];
        groups.garuda-linux = "reporter";
      };
      "garuda-linux/teams/devops".members = [
        "JustTNE"
        "dr460nf1r3"
      ];
      "garuda-linux/teams/firedragon" = {
        members = [ "stefanwimmer128" ];
        groups."garuda-linux/firedragon" = "owner";
      };
    };
  };
}
