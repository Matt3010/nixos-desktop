{ config, lib, ... }:

# Cartelle fisse e ordine
#   ~/Progetti   tutti i progetti, sull'SSD (veloce); ognuno può avere il
#                suo .envrc per l'ambiente di sviluppo (ambienti.nix)
#   ~/Condivisa  la cartella condivisa con Windows sull'HDD
#                (A:\Condivisa su Windows, modules/hdd.nix)
# Entrambe sono nella barra laterale del file manager.
{
  home.file."Condivisa".source =
    config.lib.file.mkOutOfStoreSymlink "/mnt/condiviso/Condivisa";

  home.activation.cartellaProgetti = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/Progetti"
  '';

  gtk.gtk3.bookmarks = [
    "file://${config.home.homeDirectory}/Progetti Progetti"
    "file://${config.home.homeDirectory}/Condivisa Condivisa"
  ];

  # Cache: quello che in ~/.cache non viene usato da 30 giorni si cancella
  # da solo (le app lo ricreano se serve)
  systemd.user.tmpfiles.rules = [ "e %h/.cache - - - 30d" ];
}
