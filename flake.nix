{
  description = "NixOS + Home Manager setup (stable nixpkgs, unstable for selected packages)";

  inputs = {
    # Newest stable release: NixOS 26.11
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Unstable channel, used only for a few selected packages
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Home Manager matching the stable release
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative KDE Plasma settings for Home Manager
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # Third-party flake: Helium browser (uses upstream prebuilt binaries)
    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nixpkgs-unstable, home-manager, plasma-manager, helium, ... }:
    let
      system = "x86_64-linux";

      # Separate package set from the unstable channel
      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      # Project templates: nix flake init -t ~/dotfiles#expo
      templates.expo = {
        path = ./templates/expo;
        description = "Expo development shell with Android SDK and emulator";
      };

      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit system;

        # Makes pkgs-unstable and third-party flake outputs available in configuration.nix
        specialArgs = { inherit pkgs-unstable helium; };

        modules = [
          ./hosts/nixos/configuration.nix

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit pkgs-unstable; };
            home-manager.sharedModules = [ plasma-manager.homeModules.plasma-manager ];
            home-manager.users.himmel = import ./home/himmel.nix;
          }
        ];
      };
    };
}
