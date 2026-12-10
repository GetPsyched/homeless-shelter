{pkgs, ...}: {
  users.users.primary.packages = [pkgs.datagrip];

  persist.state.homeDirectories = [
    ".config/JetBrains"
    ".local/share/JetBrains"
    ".java"
  ];

  nixpkgs.config.allowUnfreePackages = ["datagrip"];
}
