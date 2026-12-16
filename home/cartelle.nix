{ config, lib, imp, ... }:

# Cartelle fisse e ordine
#   ~/Progetti           tutti i progetti, sull'SSD (veloce); ognuno può
#                        avere il suo .envrc (ambienti.nix)
#   /mnt/dati/Scaricati  i download, sull'HDD: i file grandi non riempiono
#                        l'SSD (Chrome e le altre app salvano lì)
# Tutte e due sono nella barra laterale del file manager.
{
  home.activation.cartellaProgetti = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/Progetti"
  '';

  # cartelle dell'utente (file manager, finestre "Salva"): in italiano
  xdg.userDirs = {
    enable = true;
    download = "${imp.hdd.cartella}/Scaricati";
    documents = "${config.home.homeDirectory}/Documenti";
    pictures = "${config.home.homeDirectory}/Immagini";
    videos = "${config.home.homeDirectory}/Video";
    music = "${config.home.homeDirectory}/Musica";
    desktop = null; # Hyprland non ha icone sul desktop
    templates = null;
    publicShare = null;
  };

  gtk.gtk3.bookmarks = [
    "file://${config.home.homeDirectory}/Progetti Progetti"
    "file://${imp.hdd.cartella}/Scaricati Scaricati"
  ];

  # Cache: quello che in ~/.cache non viene usato da 30 giorni si cancella
  # da solo (le app lo ricreano se serve)
  systemd.user.tmpfiles.rules = [ "e %h/.cache - - - 30d" ];
}
