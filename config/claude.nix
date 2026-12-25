{
  config,
  pkgs,
  ...
}: {
  users.users.primary.packages = [pkgs.claude-code];

  nixpkgs.config.allowUnfreePackages = ["claude-code"];

  environment.sessionVariables.CLAUDE_CONFIG_DIR = "${config.users.users.primary.home}/.config/claude";

  persist.state.homeDirectories = [".config/claude"];
}
