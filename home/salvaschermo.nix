{ ... }:

# Senza usare il PC:
#    5 min → salvaschermo: barra e finestre spariscono, resta solo lo
#            sfondo che si muove (home/sfondo); torna tutto appena muovi
#            il mouse o premi un tasto
#   10 min → blocco schermo
#   15 min → monitor spenti
# Lo sfondo si ferma piano anche sui monitor coperti dalle finestre
# (home/sfondo) e riparte piano quando si scoprono.
# Con lo schermo bloccato o spento lo sfondo si ferma (non consuma la
# scheda video); dopo la sospensione riparte da capo.
# Non scatta mentre guardi un video o un gioco è a schermo intero
# (regola "idle_inhibit" in hyprland/60-regole.lua).
{
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        # prima del blocco lo sfondo a puntini copre le finestre: la
        # schermata di blocco (una foto dello schermo) non le mostra
        lock_cmd = "pidof hyprlock || { sfondo riposo; sleep 1; sfondo pausa; hyprlock; sfondo sveglia; sfondo riprendi; }";
        before_sleep_cmd = "loginctl lock-session";
        # "sfondo" riparte: dopo giorni di fila l'animazione andrebbe a scatti
        after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'; sfondo";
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
          on-timeout = "sfondo pausa; hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
          on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'; pidof hyprlock || sfondo riprendi";
        }
      ];
    };
  };
}
