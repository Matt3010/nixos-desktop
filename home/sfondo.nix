{ pkgs, lib, ... }:

# Sfondo del desktop, scelto con il mouse da Waypaper:
# apri "Waypaper" (SUPER + Spazio → "waypaper"), vedi le anteprime delle
# immagini in ~/Immagini/Sfondi e clicca quella che vuoi. La scelta
# resta salvata e viene rimessa a ogni accesso.
# Per aggiungere sfondi basta copiarli in ~/Immagini/Sfondi.
let
  predefinito = pkgs.nixos-artwork.wallpapers.catppuccin-mocha.src;
in
{
  home.packages = with pkgs; [
    waypaper
    swaybg # disegna lo sfondo, usato da Waypaper
  ];

  # Primo avvio: cartella degli sfondi con quello predefinito e
  # impostazioni iniziali di Waypaper (poi le gestisce lui)
  home.activation.sfondi = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/Immagini/Sfondi" "$HOME/.config/waypaper"
    if [ ! -f "$HOME/Immagini/Sfondi/nixos-catppuccin.png" ]; then
      cp --no-preserve=mode ${predefinito} "$HOME/Immagini/Sfondi/nixos-catppuccin.png"
    fi
    if [ ! -f "$HOME/.config/waypaper/config.ini" ]; then
      cat > "$HOME/.config/waypaper/config.ini" <<FINE
    [Settings]
    folder = ~/Immagini/Sfondi
    wallpaper = ~/Immagini/Sfondi/nixos-catppuccin.png
    backend = swaybg
    monitors = All
    fill = fill
    FINE
    fi
  '';
}
