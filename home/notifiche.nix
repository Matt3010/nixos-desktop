{ imp, ... }:

let
  c = imp.colori;
in

# Notifiche in alto a destra, monospace come la barra
{
  services.mako = {
    enable = true;
    settings = {
      font = "${imp.font.mono} ${toString imp.font.dimensione}";
      background-color = "#${c.sfondo}f0";
      text-color = "#${c.testo}";
      border-color = "#${c.bordo}";
      border-size = 1;
      border-radius = imp.aspetto.arrotondamento;
      padding = "12";
      margin = "12";
      default-timeout = 5000;
    };
  };
}
