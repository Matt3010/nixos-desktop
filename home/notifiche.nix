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
      # stesso bordo destro della barra e delle finestre
      margin = toString imp.aspetto.spazioDalBordo;
      padding = "12,16";
      width = 360;
      max-visible = 4;
      default-timeout = 5000;
      # le notifiche importanti (es. un disco che si guasta) restano finché
      # non le chiudi
      "urgency=critical".default-timeout = 0;
    };
  };
}
