{ ... }:

# Barra di ricerca stile Spotlight (Vicinae): SUPER + Spazio
# App, calcolatrice, file, emoji, comandi di sistema.
# Gira in background per aprirsi all'istante; le sue impostazioni
# si possono cambiare anche dalla sua finestra (restano salvate).
{
  programs.vicinae = {
    enable = true;
    systemd.enable = true;
    mutableSettings = true;
    settings = {
      font.normal.family = "JetBrainsMono Nerd Font";
      launcher_window.rounding = 6; # come il resto del desktop
      theme = {
        dark.name = "catppuccin-mocha";
        light.name = "catppuccin-latte";
      };
    };
  };
}
