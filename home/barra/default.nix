{ ... }:

# Barra in alto: due pillole ai lati (waybar) e il dock al centro
{
  imports = [
    ./waybar.nix
    ./dock.nix
    ./icone.nix
    ./spegnimento.nix
  ];
}
