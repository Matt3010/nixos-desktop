{ pkgs, lib, imp, ... }:

# Sfondo del desktop, scelto con il mouse da Waypaper:
# apri "Waypaper" (SUPER + Spazio → "waypaper"), vedi le anteprime delle
# immagini in ~/Immagini/Sfondi e clicca quella che vuoi. La scelta
# resta salvata e viene rimessa a ogni accesso.
# Per aggiungere sfondi basta copiarli in ~/Immagini/Sfondi.
let
  # sfondo di partenza: dipende dalla palette (colori.nix)
  predefinito = pkgs.nixos-artwork.wallpapers.${imp.colori.sfondoPredefinito}.src;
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
    # sfondo di partenza (si aggiorna se cambi palette)
    cp --no-preserve=mode ${predefinito} "$HOME/Immagini/Sfondi/nixos.png"
    if [ ! -f "$HOME/.config/waypaper/config.ini" ]; then
      cat > "$HOME/.config/waypaper/config.ini" <<FINE
    [Settings]
    folder = ~/Immagini/Sfondi
    wallpaper = ~/Immagini/Sfondi/nixos.png
    backend = swaybg
    monitors = All
    fill = fill
    FINE
    fi
  '';
}
