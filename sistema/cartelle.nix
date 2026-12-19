{ lib, imp, ... }:

# Le cartelle della home: dove sono si decide in impostazioni.nix (posti).
let
  p = imp.posti;
in
{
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
    projects = p.progetti;
    desktop = null; # Hyprland non ha icone sul desktop
    templates = null;
    publicShare = null;
  };

  gtk.gtk3.bookmarks = [
    "file://${p.progetti} Progetti"
    "file://${p.scaricati} Scaricati"
  ];

  # ~/.cache: si cancella quello che non si usa da 30 giorni
  systemd.user.tmpfiles.rules = [ "e %h/.cache - - - 30d" ];
}
