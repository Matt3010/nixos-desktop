{ pkgs, imp, ... }:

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
      package = pkgs.nerd-fonts.${imp.font.pacchettoMono};
      name = imp.font.mono;
      size = 13;
    };
    # Stesso arrotondamento del resto del desktop
    extraCss = ''
      * { border-radius: ${toString imp.aspetto.arrotondamento}px; }
    '';
    settings = {
      background = {
        path = "${pkgs.nixos-artwork.wallpapers.${imp.colori.sfondoPredefinito}.src}";
        fit = "Cover";
      };
      GTK.application_prefer_dark_theme = true;
    };
  };
}
