{ ... }:

# Configurazione utente: ogni file è un componente del desktop
{
  imports = [
    ./hyprland.nix
    ./barra
    ./apps
    ./terminale.nix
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
