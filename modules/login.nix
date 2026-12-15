{ pkgs, ... }:

# Login grafico (ReGreet): sfondo, scelta utente e password, ricorda l'ultima sessione
{
  services.displayManager.regreet = {
    enable = true;
    # Con due monitor il login compare solo sull'ultimo collegato
    # (l'altro resta nero fino all'accesso); "-m extend" li unirebbe in uno
    # schermo unico con il riquadro della password a cavallo dei due
    cageArgs = [ "-s" "-d" "-m" "last" ];
    theme = {
      package = pkgs.adw-gtk3;
      name = "adw-gtk3-dark";
    };
    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
    };
    font = {
      package = pkgs.nerd-fonts.jetbrains-mono;
      name = "JetBrainsMono Nerd Font";
      size = 13;
    };
    # Stesso arrotondamento del resto del desktop
    extraCss = ''
      * { border-radius: 6px; }
    '';
    settings = {
      background = {
        path = "${pkgs.nixos-artwork.wallpapers.catppuccin-mocha.src}";
        fit = "Cover";
      };
      GTK.application_prefer_dark_theme = true;
    };
  };
}
