{ pkgs, ... }:

# Sfondo del desktop: per cambiarlo sostituisci il percorso dell'immagine
{
  home.packages = [ pkgs.swaybg ];

  home.file.".local/share/sfondo.png".source =
    pkgs.nixos-artwork.wallpapers.catppuccin-mocha.src;
}
