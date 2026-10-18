{inputs, ...}: hostname: {
  modules ? [],
  system ? "x86_64-linux",
  class ? "nixos",
}: let
  inherit (inputs) self;
  inherit (inputs.nixpkgs) lib;

  inherit (lib.modules) mkIf;

  mkSystemFor = {
    darwin = inputs.nix-darwin.lib.darwinSystem;
    nixos = inputs.nixpkgs.lib.nixosSystem;
  };
in
  mkSystemFor.${class} {
    modules =
      [
        {
          networking.hostName = hostname;
          nixpkgs.hostPlatform = system;
          system.configurationRevision = self.shortRev or self.dirtyShortRev or null;
        }

        ../hosts/${hostname}
        ../modules
      ]
      ++ modules;

    specialArgs = {inherit inputs;};
  }
