{
  description = "NixOS + Hyprland di Matteo";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11"; # versione stabile: solo correzioni

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11"; # stessa versione di NixOS
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }@inputs:
  let
    # Impostazioni condivise (utente, colori, font...): vedi impostazioni.nix
    imp = import ./impostazioni.nix;
    system = "x86_64-linux";

    # Pacchetti per gli ambienti di sviluppo (l'SDK Android chiede di
    # accettarne la licenza)
    pkgsSviluppo = import nixpkgs {
      inherit system;
      config = {
        allowUnfree = true;
        android_sdk.accept_license = true;
      };
    };
  in {
    nixosConfigurations.${imp.hostname} = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs imp; };
      modules = [
        ./hosts/pc-fisso-matteo

        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "backup";
          home-manager.extraSpecialArgs = { inherit inputs imp; };
          home-manager.users.${imp.utente} = import ./home;
        }
      ];
    };

    # Ambienti di sviluppo: nix develop ~/nixos-desktop#<nome> (vedi ambienti.nix)
    devShells.${system} = import ./ambienti.nix { pkgs = pkgsSviluppo; };
  };
}
