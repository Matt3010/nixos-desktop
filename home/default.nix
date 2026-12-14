{ ... }:

# Configurazione utente: ogni file è un componente del desktop
{
  imports = [
    ./hyprland
    ./barra
    ./apps
    ./terminale.nix
    ./node.nix
    ./git.nix
    ./dischi.nix
    ./screenshot.nix
    ./luce-notturna.nix
    ./ricerca.nix
    ./tema.nix
    ./sfondo.nix
    ./notifiche.nix
    ./salvaschermo.nix
    ./blocco.nix
  ];

  # Stesso valore di system.stateVersion
  home.stateVersion = "26.11";
}
