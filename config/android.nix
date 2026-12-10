{pkgs, ...}: {
  hjem.users.primary.packages = with pkgs; [androidenv.androidPkgs.platform-tools samloader-rs];

  nixpkgs.config.allowUnfreePackages = ["android-sdk-platform-tools" "platform-tools"];
}
