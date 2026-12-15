{ ... }:

# Senza usare il PC:
#    5 min → salvaschermo: barra e finestre spariscono, resta solo lo
#            sfondo che si muove (home/sfondo); torna tutto appena muovi
#            il mouse o premi un tasto
#   10 min → blocco schermo
#   15 min → monitor spenti
# Non scatta mentre guardi un video o un gioco è a schermo intero
# (regola "idle_inhibit" in hyprland/60-regole.lua).
{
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
          on-timeout = "sfondo riposo";
          on-resume = "sfondo sveglia";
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
