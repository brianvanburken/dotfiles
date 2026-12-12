{
  isDarwin,
  lib,
  pkgs,
  user,
  ...
}:

{
  # Commits are signed with the SSH agent's key, and the pre-commit hook scans for secrets
  imports = [
    ./gitleaks.nix
    ./ssh.nix
  ];

  environment.systemPackages = with pkgs; [
    delta
    git
  ];

  home-manager.users.${user.name}.programs.git = {
    enable = true;
    # Installed for every user above
    package = null;

    ignores = [
      "*.bak"
      "*.tmp"
      "*.temp"
      "*.old"
      # macOS
      ".DS_Store"
      # (Neo)Vim
      "*.swap"
      ".vim"
      # direnv and env files
      ".env"
      ".envrc"
      ".direnv/"
      # AI tools
      "CLAUDE.local.md"
      ".claude/*"
      "!.claude/skills/"
      "!.claude/agents/"
      "!.claude/hooks/"
      "!.claude/commands/"
      "**/.claude/settings.local.json"
    ];

    settings = {
      user = {
        name = "Brian van Burken";
        email = "brianvanburken@users.noreply.github.com";
        useConfigOnly = true;
      };

      init.defaultBranch = "main";

      core = {
        hooksPath = "${./git/hooks}";
        # Don't flag trailing whitespace or CR at EOL as whitespace errors in diffs
        whitespace = "-trailing-space,cr-at-eol";
        pager = "delta";
      };

      advice.statusHints = false;

      alias = {
        lastchange = "log -p -n 1";
        trim = "!git remote prune origin && git gc";
      };

      commit.gpgsign = true;
      # Sort tags as version numbers whenever applicable, so 1.10.2 is AFTER 1.2.0.
      tag = {
        sort = "version:refname";
        gpgsign = true;
      };
      gpg = {
        format = "ssh";
        ssh = {
          # Local only, setup/install-macos.sh and setup/install-nixos.sh write it from GitHub's signing keys
          allowedSignersFile = "~/.ssh/allowed_signers";
          # Sign with the first key in the agent, so no key path is configured
          defaultKeyCommand = "ssh-add -L";
        };
      };

      push = {
        autoSetupRemote = true;
        followTags = true;
      };
      pull.rebase = true;
      fetch = {
        parallel = 0;
        prune = true;
        all = true;
      };
      rebase = {
        autoStash = true;
        missingCommitsCheck = "warn";
        autoSquash = true;
        updateRefs = true;
      };
      merge.conflictstyle = "zdiff3";
      rerere.enabled = true;

      log = {
        # Use abbrev SHAs whenever possible/relevant instead of full 40 chars
        abbrevCommit = true;
        showSignature = true;
      };
      status = {
        branch = true;
        showStash = true;
      };
      branch.sort = "committerdate";
      feature.manyFiles = true;

      diff = {
        colorMoved = "plain";
        interHunkContext = 10;
        algorithm = "histogram";
        mnemonicPrefix = true;
      };
      interactive = {
        diffFilter = "delta --color-only";
        singleKey = true;
      };
      delta = {
        # Use n and N to move between diff sections
        navigate = true;
        line-numbers = true;
        syntax-theme = "ansi";
        commit-style = "raw";
        hunk-header-style = "syntax";
        minus-style = "red";
        minus-non-emph-style = "red";
        minus-emph-style = "reverse red";
        minus-empty-line-marker-style = "normal red";
        zero-style = "syntax";
        plus-style = "bold green";
        plus-non-emph-style = "bold green";
        plus-emph-style = "reverse green";
        plus-empty-line-marker-style = "normal green";
        grep-file-style = "blue";
        grep-line-number-style = "blue";
        whitespace-error-style = "reverse magenta";
      };
    }
    // lib.optionalAttrs isDarwin {
      credential.helper = "osxkeychain";
    };
  };
}
