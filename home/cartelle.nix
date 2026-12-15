{ config, lib, ... }:

# Cartelle fisse e ordine
#   ~/Progetti   tutti i progetti, sull'SSD (veloce); ognuno può avere il
#                suo .envrc per l'ambiente di sviluppo (ambienti.nix)
# È nella barra laterale del file manager.
{
  home.activation.cartellaProgetti = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/Progetti"
  '';

  gtk.gtk3.bookmarks = [
    "file://${config.home.homeDirectory}/Progetti Progetti"
  ];

  # Cache: quello che in ~/.cache non viene usato da 30 giorni si cancella
  # da solo (le app lo ricreano se serve)
  systemd.user.tmpfiles.rules = [ "e %h/.cache - - - 30d" ];
}
