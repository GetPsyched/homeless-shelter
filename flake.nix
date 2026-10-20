{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    nixpkgs-patch-citrix = {
      url = "https://github.com/nixos/nixpkgs/pull/582393.diff";
      flake = false;
    };
    nixpkgs-patch-hytale = {
      url = "https://github.com/nixos/nixpkgs/pull/479368.diff";
      flake = false;
    };
    nixpkgs-patch-nuvio = {
      url = "https://github.com/nixos/nixpkgs/compare/master...getpsyched:nuvio-desktop.diff";
      flake = false;
    };

    hjem.follows = "hjem-rum/hjem";
    hjem-rum.url = "github:getpsyched/hjr-wrapped/queued";
    hjem-rum.inputs.nixpkgs.follows = "nixpkgs";

    impermanence.url = "github:nix-community/impermanence/refs/pull/329/head";
    impermanence.inputs.nixpkgs.follows = "";
    impermanence.inputs.home-manager.follows = "";

    nixos-hardware.url = "github:nixos/nixos-hardware";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";

    nib.url = "github:manic-systems/nib";
    nib.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    ...
  }: let
    inherit (self) outputs;
    inherit (nixpkgs) lib;

    systems = {
      riscv64-linux = ["drone"];
      x86_64-linux = ["goldfish" "piglin" "potato"];
    };
    forAllSystems = lib.genAttrs (builtins.attrNames systems);

    mkSystem = import ./lib/builders.nix {inherit inputs;};
  in {
    checks = forAllSystems (system:
      lib.listToAttrs (map (
          name: lib.nameValuePair name outputs.nixosConfigurations.${name}.config.system.build.toplevel
        )
        systems.${system}));

    nixosConfigurations = builtins.mapAttrs mkSystem {
      drone = {system = "riscv64-linux";};
      goldfish = {};
      piglin = {};
      potato = {};
    };

    overlays = import ./overlays {inherit inputs lib;};

    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };
}
