{ lib, imp, ... }:

# Il desktop: un file (o una cartella) per ogni pezzo, col suo nome.
# Colori, font, spazi e sfondo si cambiano prima di tutto in impostazioni.nix.
{
  # parte di sistema
  imports = [
    ./hyprland/sistema.nix
    ./login.nix
    ./font.nix
  ];

  # la lista del dock si scrive in app.nix (app.dock): qui si dichiara
  options.app.dock = lib.mkOption {
    type = lib.types.listOf lib.types.attrs;
    default = [ ];
  };

  # parte del tuo utente
  config.home-manager.users.${imp.utente}.imports = [
    ./hyprland
    ./barra
    ./sfondo
    ./ricerca.nix
    ./notifiche.nix
    ./blocco.nix
    ./inattivita.nix
    ./screenshot.nix
    ./luce-notturna.nix
    ./luminosita.nix
    ./tema.nix
    ./pulsanti-app.nix
    ./terminale.nix
    ./permessi.nix
  ];
}
