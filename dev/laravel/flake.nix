{
  description = "Ambiente di sviluppo Laravel + Angular";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          php84
          php84Packages.composer
          nodejs_22
          mariadb
        ];
        shellHook = ''
          echo "PHP $(php -r 'echo PHP_VERSION;') - Node $(node --version)"
        '';
      };
    };
}
