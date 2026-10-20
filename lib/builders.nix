{inputs, ...}: hostname: {
  modules ? [],
  system ? "x86_64-linux",
  class ? "nixos",
}: let
  inherit (inputs) self;
  inherit (inputs.nixpkgs) lib;

  inherit (builtins) attrNames filter intersectAttrs match;
  inherit (lib.attrsets) genAttrs;
  inherit (lib.modules) mkIf;

  patches = map (name: inputs.${name}.outPath) (filter (name: match "^nixpkgs-patch-.*" name != null) (attrNames inputs));
  nixpkgs' =
    if patches == []
    then inputs.nixpkgs
    else let
      src = (import inputs.nixpkgs {inherit system;}).applyPatches {
        name = "nixpkgs-patched";
        src = inputs.nixpkgs;
        inherit patches;
      };
      outputs = (import "${src}/flake.nix").outputs {self = flake;};
      flake = outputs // intersectAttrs (genAttrs ["rev" "shortRev" "lastModified" "lastModifiedDate" "narHash"] (_: null)) inputs.nixpkgs // {outPath = src;};
    in
      outputs;

  mkSystemFor = {
    darwin = inputs.nix-darwin.lib.darwinSystem;
    nixos = nixpkgs'.lib.nixosSystem;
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
