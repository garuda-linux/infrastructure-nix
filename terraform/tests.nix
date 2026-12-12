{ lib, runCommand }:
let
  helpers = import ./lib/helpers.nix;
  tf = import ./lib/tf.nix { inherit lib; };

  throws = v: !(builtins.tryEval (builtins.deepSeq v v)).success;

  failures = lib.runTests {
    testEscape = {
      expr = tf.escape {
        a = "\${x} %{y} $z";
        b = [ "\${x}" ];
        c = 1;
      };
      expected = {
        a = "$\${x} %%{y} $z";
        b = [ "$\${x}" ];
        c = 1;
      };
    };

    testName = {
      expr = map tf.name [
        "garudalinux.org"
        "*.garudalinux.org A"
        "9front"
        "a/b"
      ];
      expected = [
        "garudalinux_org"
        "__garudalinux_org_A"
        "_9front"
        "a_b"
      ];
    };

    testEntries = {
      expr = tf.entries (key: "org_${key}") { ".github" = 1; };
      expected.org__github = {
        key = ".github";
        value = 1;
      };
    };

    testEntriesCollision = {
      expr = throws (
        tf.entries (key: key) {
          "a.b" = 1;
          "a-b" = 2;
        }
      );
      expected = true;
    };

    testNested = {
      expr = tf.nested (parent: k: "${parent}_${k}") "members" {
        devops.members.alice = 1;
        web.members = { };
      };
      expected.devops_alice = {
        key = "devops/alice";
        parent = "devops";
        k = "alice";
        value = 1;
      };
    };

    testBody = {
      expr = tf.body [ "adopt" ] {
        adopt = true;
        description = "\${x}";
      };
      expected.description = "$\${x}";
    };

    testImports = {
      expr = tf.imports { provider = "github.org"; } "github_repository" {
        org_a = {
          key = "a";
          value.adopt = true;
        };
        org_b = {
          key = "b";
          value.adopt = false;
        };
      } (e: e.key);
      expected = [
        {
          to = "github_repository.org_a";
          id = "a";
          provider = "github.org";
        }
      ];
    };

    testGrants = {
      expr = helpers.grants {
        admin = [ "infra" ];
        push = [
          "nyx"
          "router"
        ];
      };
      expected = {
        infra.permission = "admin";
        nyx.permission = "push";
        router.permission = "push";
      };
    };

    testByLevelDuplicate = {
      expr = throws (
        helpers.roles {
          admin = [ "alice" ];
          member = [ "alice" ];
        }
      );
      expected = true;
    };

    testGitlabMembers = {
      expr = helpers.gitlabMembers { alice = 7; } { owner = [ "alice" ]; };
      expected.alice = {
        access_level = "owner";
        user_id = 7;
      };
    };

    testPresets = {
      expr = helpers.archived {
        a = helpers.private (helpers.prSquash { allow_rebase_merge = true; });
      };
      expected.a = {
        allow_merge_commit = false;
        allow_rebase_merge = true;
        delete_branch_on_merge = true;
        squash_merge_commit_title = "PR_TITLE";
        squash_merge_commit_message = "PR_BODY";
        visibility = "private";
        archived = true;
      };
    };
  };
in
runCommand "lib-tests" { } (
  if failures == [ ] then
    "touch $out"
  else
    throw "lib tests failed: ${lib.generators.toPretty { } failures}"
)
