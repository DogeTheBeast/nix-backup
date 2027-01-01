{
  description = "giratina config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.11";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    matui.url = "github:DogeTheBeast/matui";
    pvpn-nur = {
      url = "github:claymorwan/nurpkgs/chore/nix_update_actions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    xremap-flake.url = "github:xremap/nix-flake";
    loco-fxa.url = /home/doge/packages/loco-fxa/flake.nix;
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      stylix,
      sops-nix,
      nixvim,
      nur,
      matui,
      pvpn-nur,
      xremap-flake,
      loco-fxa,
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      pkgsUnstable = import nixpkgs-unstable { inherit system; };
    in
    {
      nixosConfigurations.giratina = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit pkgsUnstable;
        };
        inherit system;
        modules = [
          ./configuration.nix
          {
            nixpkgs.config = {
              allowUnfree = true;
            };

            nixpkgs.overlays = [
              (final: prev: {
                pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
                  (finalPython: prevPython: {
                    pillow-jxl-plugin = prevPython.pillow-jxl-plugin.overridePythonAttrs {
                      doCheck = false;
                    };
                  })
                ];
              })
            ];
          }

          stylix.nixosModules.stylix
          nur.modules.nixos.default
          pvpn-nur.nixosModules.pvpn
          sops-nix.nixosModules.sops
          xremap-flake.nixosModules.default
          loco-fxa.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            home-manager.users.doge.imports = [
              nixvim.homeModules.nixvim
              matui.homeModules.default
              # xremap-flake.homeManagerModules.default
              ./home.nix
            ];
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = {
              inherit pkgsUnstable;
            };
          }
        ];
      };
    };
}
