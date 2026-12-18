{ ... }:

# Barra unica in alto: waybar ai lati, il dock al centro
{
  imports = [
    ./waybar.nix
    ./dock.nix
    ./statistiche.nix
    ./icone.nix
    ./spegnimento.nix
  ];
}
