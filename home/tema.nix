{ pkgs, ... }:

let
  # Passa da scuro a chiaro e viceversa (pulsante ☾/☀ nella barra).
  # Cambia tema delle finestre, icone e preferenza chiaro/scuro che
  # Chrome, VS Code ("segui il sistema") e le app GTK leggono da sole.
  # Ad ogni rebuild torna scuro, il predefinito.
  temaChiaroScuro = pkgs.writeShellScriptBin "tema-chiaro-scuro" ''
    dconf=${pkgs.dconf}/bin/dconf
    chiave=/org/gnome/desktop/interface
    attuale=$($dconf read $chiave/color-scheme)

    if [ "$1" = "stato" ]; then
      if [ "$attuale" = "'prefer-light'" ]; then echo "☀"; else echo "☾"; fi
      exit 0
    fi

    if [ "$attuale" = "'prefer-light'" ]; then
      $dconf write $chiave/color-scheme "'prefer-dark'"
      $dconf write $chiave/gtk-theme "'adw-gtk3-dark'"
      $dconf write $chiave/icon-theme "'Papirus-Dark'"
    else
      $dconf write $chiave/color-scheme "'prefer-light'"
      $dconf write $chiave/gtk-theme "'adw-gtk3'"
      $dconf write $chiave/icon-theme "'Papirus'"
    fi

    # aggiorna l'icona nella barra
    pkill -RTMIN+8 waybar || true
  '';
in
{
  home.packages = [ temaChiaroScuro ];

  # Predefinito: tema scuro, icone Papirus, cursore Bibata
  gtk = {
    enable = true;
    theme = {
      package = pkgs.adw-gtk3;
      name = "adw-gtk3-dark";
    };
    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };
    font = {
      package = pkgs.inter;
      name = "Inter";
      size = 11;
    };
  };

  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
    gtk.enable = true;
    hyprcursor.enable = true;
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  # App Qt (es. Telegram) con lo stesso aspetto
  qt = {
    enable = true;
    platformTheme.name = "gtk3";
  };
}
