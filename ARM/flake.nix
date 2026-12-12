{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    apple-silicon-support = {
      url = "github:nix-community/nixos-apple-silicon";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    stylix = {
      url = "github:nix-community/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.11";
      # inputs.nixpkgs.follows = "nixpkgs";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    matui.url = "github:DogeTheBeast/matui";
    pi.url = "github:lukasl-dev/pi.nix";
  };
  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      apple-silicon-support,
      nixpkgs-unstable,
      stylix,
      nixvim,
      nur,
      matui,
      pi,
    }:
    let
      system = "aarch64-linux";
      pkgs = import nixpkgs { inherit system; };
      pkgsUnstable = import nixpkgs-unstable { inherit system; };
    in
    {
      nixosConfigurations.dialga = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./configuration.nix
          {
            nixpkgs.overlays = [
              (final: prev: {
                avd-fw = pkgsUnstable.avd-fw;
              })
            ];
          }
          apple-silicon-support.nixosModules.apple-silicon-support
          stylix.nixosModules.stylix
          nur.modules.nixos.default
          nur.repos.claymorwan.nixosModules.pvpn
          home-manager.nixosModules.home-manager
          {
            home-manager.users.doge.imports = [
              ./home.nix
              nixvim.homeModules.nixvim
              matui.homeModules.default
              pi.homeModules.default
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
