{ pkgs, imp, ... }:

{
  # Tema scuro per tutte le app, icone Papirus, cursore Bibata, font monospace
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
    # Font monospace anche nelle app, per lo stile da terminale
    font = {
      package = pkgs.nerd-fonts.jetbrains-mono;
      name = imp.font.mono;
      size = imp.font.dimensione;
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
