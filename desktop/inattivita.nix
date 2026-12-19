{ config, imp, ... }:

# Blocco e spegnimento dello schermo quando non usi il PC (minuti in
# impostazioni.nix, schermo). Con lo schermo bloccato o spento lo sfondo si
# ferma, per non consumare la scheda video.
# Non scatta mentre guardi un video a schermo intero
# (regola "idle_inhibit" in hyprland/60-regole.lua).
let
  # percorso completo: hypridle gira come servizio e non ha nel PATH i
  # comandi dell'utente ("sfondo: comando non trovato")
  sfondo = "${config.home.profileDirectory}/bin/sfondo";
  blocca = "${config.home.profileDirectory}/bin/blocca";
in
{
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        # blocco dello schermo (desktop/blocco.nix), che ferma anche lo sfondo
        lock_cmd = blocca;
        # prima della sospensione aspetta che lo schermo sia bloccato
        inhibit_sleep = 3;
        before_sleep_cmd = blocca;
        # "sfondo" riparte: dopo giorni di fila l'animazione andrebbe a scatti
        after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'; ${sfondo}";
      };
      listener = [
        {
          timeout = imp.schermo.blocco * 60;
          on-timeout = blocca;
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
