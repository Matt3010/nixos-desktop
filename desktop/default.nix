{ lib, imp, ... }:

# ===================================================================
#  IL DESKTOP: tutto quello che vedi sullo schermo
# ===================================================================
#  Un file (o una cartella) per ogni pezzo: per cambiarne uno apri il file
#  con il suo nome. Colori, font, spazi e sfondo si cambiano prima di
#  tutto in impostazioni.nix.
#
#    hyprland/       finestre: monitor, aspetto, barre del titolo, regole,
#                    scorciatoie da tastiera (70-scorciatoie.lua)
#    barra/          la barra in alto, con il dock (dock.nix) e il menu ⏻
#    sfondo/         lo sfondo animato a puntini
#    login.nix       la schermata di accesso
#    blocco.nix      la schermata di blocco
#    salvaschermo.nix  dopo quanto si blocca e si spegne (minuti: impostazioni.nix)
#    notifiche.nix   le notifiche in alto a destra
#    ricerca.nix     la ricerca (SUPER + Spazio)
#    screenshot.nix  gli screenshot (ALT + SHIFT + 2)
#    luminosita.nix  luce-notturna.nix
#    tema.nix        tema scuro, icone, cursore e font delle app
#    font.nix        i font installati
#    terminale.nix   il terminale (kitty)
#    pulsanti-app.nix  niente pulsanti doppi accanto ai pallini colorati
#    permessi.nix    la finestra che chiede la password
# ===================================================================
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
    ./salvaschermo.nix
    ./screenshot.nix
    ./luce-notturna.nix
    ./luminosita.nix
    ./tema.nix
    ./pulsanti-app.nix
    ./terminale.nix
    ./permessi.nix
  ];
}
