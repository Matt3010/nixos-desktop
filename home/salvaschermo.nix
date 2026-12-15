{ pkgs, imp, ... }:

# Senza usare il PC:
#    5 min → salvaschermo: pioggia di Matrix a caratteri su tutti e due i
#            monitor; si chiude appena muovi il mouse o premi un tasto
#   10 min → blocco schermo
#   15 min → monitor spenti
# (non scatta mentre guardi un video o giochi a schermo intero)
let
  salvaschermo = pkgs.writeShellApplication {
    name = "salvaschermo";
    runtimeInputs = [ pkgs.jq pkgs.cmatrix ];
    text = ''
      # Un terminale a tutto schermo per ogni monitor, con cmatrix dentro
      # (-b caratteri in grassetto, -u velocità, -C colore)
      for monitor in $(hyprctl monitors -j | jq -r '.[].name'); do
        hyprctl dispatch "hl.dsp.exec_cmd(\"kitty --class salvaschermo -o confirm_os_window_close=0 -e cmatrix -b -u 5 -C ${imp.colori.salvaschermo}\", { monitor = \"$monitor\", fullscreen = true })"
      done
    '';
  };
in
{
  home.packages = [ salvaschermo pkgs.cmatrix ];

  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
      };
      listener = [
        {
          timeout = 300;
          on-timeout = "salvaschermo";
          on-resume = "pkill -f 'kitty --class salvaschermo'";
        }
        {
          timeout = 600;
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = 900;
          on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
          on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
        }
      ];
    };
  };
}
