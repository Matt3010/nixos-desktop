{ config, imp, ... }:

# Senza usare il PC (minuti in impostazioni.nix, schermo):
#    5 min → salvaschermo: barra e finestre spariscono, resta solo lo
#            sfondo che si muove (desktop/sfondo); torna tutto appena muovi
#            il mouse o premi un tasto
#   30 min → blocco schermo
#   45 min → monitor spenti
# Lo sfondo si ferma piano anche sui monitor coperti dalle finestre
# (desktop/sfondo) e riparte piano quando si scoprono.
# Con lo schermo bloccato o spento lo sfondo si ferma (non consuma la
# scheda video); dopo la sospensione riparte da capo.
# Non scatta mentre guardi un video o un gioco è a schermo intero
# (regola "idle_inhibit" in hyprland/60-regole.lua).
let
  # percorso completo: hypridle gira come servizio e non ha nel PATH i
  # comandi dell'utente ("sfondo: comando non trovato")
  sfondo = "${config.home.profileDirectory}/bin/sfondo";
in
{
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        # il blocco parte subito; lo sfondo intanto si ferma (dietro il
        # blocco non si vede) e riparte allo sblocco
        lock_cmd = "pidof hyprlock || { ${sfondo} pausa & hyprlock; ${sfondo} riprendi; }";
        # prima della sospensione aspetta che lo schermo sia bloccato
        inhibit_sleep = 3;
        before_sleep_cmd = "loginctl lock-session";
        # "sfondo" riparte: dopo giorni di fila l'animazione andrebbe a scatti
        after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'; ${sfondo}";
      };
      listener = [
        {
          timeout = imp.schermo.salvaschermo * 60;
          on-timeout = "${sfondo} riposo";
          on-resume = "${sfondo} sveglia";
        }
        {
          timeout = imp.schermo.blocco * 60;
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = imp.schermo.spegnimento * 60;
          on-timeout = "${sfondo} pausa; hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
          on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'; pidof hyprlock || ${sfondo} riprendi";
        }
      ];
    };
  };
}
