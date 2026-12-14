{ ... }:

# Notifiche in alto a destra, squadrate e monospace come la barra
{
  services.mako = {
    enable = true;
    settings = {
      font = "JetBrainsMono Nerd Font 10";
      background-color = "#1e1e2ef0";
      text-color = "#cdd6f4";
      border-color = "#45475a";
      border-size = 1;
      border-radius = 0;
      padding = "12";
      margin = "12";
      default-timeout = 5000;
    };
  };
}
