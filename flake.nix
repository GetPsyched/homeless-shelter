{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    nixpkgs-citrix.url = "github:nixos/nixpkgs/refs/pull/582393/head";
    nixpkgs-hytale.url = "github:nixos/nixpkgs/refs/pull/479368/head";
    nixpkgs-nuvio.url = "github:getpsyched/nixpkgs/nuvio-desktop";

    nix-darwin.url = "github:nix-darwin/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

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
    nix-darwin,
    nixpkgs,
    ...
  }: let
    inherit (self) outputs;
    inherit (nixpkgs) lib;

    systems = {
      aarch64-darwin = ["mitsuko"];
      riscv64-linux = ["drone"];
      x86_64-linux = ["goldfish" "piglin" "potato"];
    };
    forAllSystems = lib.genAttrs (builtins.attrNames systems);

    mkConfigurations = os: modules: let
      filteredSystems = lib.filterAttrs (system: _: lib.hasSuffix "-${os}" system) systems;
      systemBuilders = {
        darwin = nix-darwin.lib.darwinSystem;
        linux = nixpkgs.lib.nixosSystem;
      };
    in
      lib.foldl' (accumulator: current:
        accumulator
        // lib.genAttrs filteredSystems.${current} (
          hostName:
            systemBuilders.${os} {
              modules =
                [
                  {
                    networking.hostName = hostName;
                    nixpkgs.hostPlatform = current;
                  }
                  ./hosts/${hostName}
                ]
                ++ modules;
              specialArgs = {inherit inputs;};
            }
        )) {} (lib.attrNames filteredSystems);
  in {
    checks = forAllSystems (system:
      lib.listToAttrs (map (
          name: lib.nameValuePair name outputs.nixosConfigurations.${name}.config.system.build.toplevel
        )
        systems.${system}));

    nixosConfigurations = mkConfigurations "linux" [
      inputs.hjem.nixosModules.default
      ./modules/steward/nixos.nix
    ];
    darwinConfigurations = mkConfigurations "darwin" [
      inputs.hjem.darwinModules.default
      ./modules/steward/darwin.nix
    ];

    overlays = import ./overlays {inherit inputs lib;};

    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };
}
