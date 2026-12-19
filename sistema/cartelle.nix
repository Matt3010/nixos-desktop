{ lib, imp, ... }:

# Le cartelle della home: dove sono si decide in impostazioni.nix (posti).
#   Progetti   tutti i progetti, sull'SSD (veloce); ognuno può avere il suo
#              .envrc (sviluppo/ambienti.nix)
#   Scaricati  i download, sull'HDD: i file grandi non riempiono l'SSD
#              (Chrome e le altre app salvano lì)
# Progetti e Scaricati sono anche nella barra laterale del file manager.
let
  p = imp.posti;
in
{
  # le cartelle della home (posti in impostazioni.nix) si creano da sole;
  # quelle sull'HDD le crea sistema/hdd.nix
  home.activation.cartelleHome = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "${p.progetti}" "${p.documenti}" "${p.immagini}" "${p.video}" "${p.musica}"
  '';

  # cartelle dell'utente (file manager, finestre "Salva"): in italiano
  xdg.userDirs = {
    enable = true;
    download = p.scaricati;
    documents = p.documenti;
    pictures = p.immagini;
    videos = p.video;
    music = p.musica;
    desktop = null; # Hyprland non ha icone sul desktop
    templates = null;
    publicShare = null;
  };

  gtk.gtk3.bookmarks = [
    "file://${p.progetti} Progetti"
    "file://${p.scaricati} Scaricati"
  ];

  # Cache: quello che in ~/.cache non viene usato da 30 giorni si cancella
  # da solo (le app lo ricreano se serve)
  systemd.user.tmpfiles.rules = [ "e %h/.cache - - - 30d" ];
}
