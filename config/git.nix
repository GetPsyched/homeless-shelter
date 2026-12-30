{
  config,
  lib,
  pkgs,
  ...
}: {
  hjem.users.primary.packages = [pkgs.difftastic];
  hjem.users.primary.rum.programs.git = {
    enable = true;

    integrations.difftastic.enable = true;

    ignore = ''
      result/
    '';

    settings = {
      user.name = "GetPsyched";
      user.email = "priyanshu@getpsyched.dev";

      # signing
      commit.gpgsign = true;
      tag.gpgsign = true;
      gpg.format = "ssh";
      gpg.ssh.program = lib.getExe' pkgs.openssh "ssh-keygen";
      user.signingKey = "${config.users.users.primary.home}/.ssh/id_ed25519.pub";

      advice.detachedHead = false;
      advice.mergeConflict = false;
      alias = {
        amend = "commit --amend --no-edit --date=now";
        co = "checkout";
        epic-fail = "reset --soft HEAD~1";
        fixup = "commit --fixup";
        ls = "log --oneline";
        squash = "!git reset --soft HEAD~1 && git commit --amend";

        # delete branch
        bye = "branch -d";
        nuke = "push origin -d";

        # difftastic
        dl = "log -p --ext-diff";
        ds = "show --ext-diff";
      };
      branch.sort = "-committerdate";
      core.fsmonitor = true;
      core.untrackedCache = true;
      core.whitespace = "trailing-space,space-before-tab";
      diff.algorithm = "histogram";
      diff.colorMoved = "default";
      help.autocorrect = true;
      init.defaultBranch = "master";
      init.defaultObjectFormat = "sha256"; # remove with Git v3
      merge.conflictstyle = "zdiff3";
      pull.rebase = true;
      push.autoSetupRemote = true;
      rebase.autoSquash = true;
      rebase.autoStash = true;
      rebase.updateRefs = true;
    };
  };
}
