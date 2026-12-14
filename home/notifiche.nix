{ ... }:

# Notifiche in alto a destra, stesso stile della barra
{
  services.mako = {
    enable = true;
    settings = {
      font = "Inter 11";
      background-color = "#1e1e2ef0";
      text-color = "#cdd6f4";
      border-color = "#89b4fa40";
      border-size = 1;
      border-radius = 14;
      padding = "12";
      margin = "12";
      default-timeout = 5000;
    };
  };
}
