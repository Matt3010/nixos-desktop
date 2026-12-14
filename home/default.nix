{ ... }:

# Configurazione utente: ogni file è un componente del desktop
{
  imports = [
    ./hyprland
    ./barra
    ./apps
    ./terminale.nix
    ./node.nix
    ./dischi.nix
    ./screenshot.nix
    ./tema.nix
    ./sfondo.nix
    ./notifiche.nix
    ./salvaschermo.nix
    ./blocco.nix
  ];

  programs.git.enable = true;

  # Stesso valore di system.stateVersion
  home.stateVersion = "26.11";
}
