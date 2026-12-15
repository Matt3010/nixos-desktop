{ pkgs, imp, ... }:

# Aggiornamenti: ogni settimana GitHub prepara una pull request con le
# versioni nuove (.github/workflows/aggiornamento.yml). Quando la approvi,
# qui compare la notifica "Aggiornamento disponibile": un clic scarica la
# configurazione e fa il rebuild in un terminale (chiede la password).
# Si può lanciare anche a mano: SUPER + Spazio → "Aggiorna il sistema".
let
  cartella = "$HOME/nixos-desktop";

  aggiornaSistema = pkgs.writeShellApplication {
    name = "aggiorna-sistema";
    runtimeInputs = [ pkgs.git ];
    text = ''
      cd "${cartella}"
      fine() { echo; echo "$1"; echo "Premi Invio per chiudere"; read -r _; exit 0; }
      echo "Scarico la configurazione..."
      git pull --ff-only || fine "Non riesco a scaricarla (rete assente o modifiche tue nella cartella): non ho cambiato niente."
      echo "Applico (serve la password)..."
      if sudo nixos-rebuild switch --flake ".#${imp.hostname}"; then
        fine "Fatto. Se qualcosa non va, al riavvio scegli la versione precedente."
      else
        fine "Qualcosa non è andato: leggi i messaggi qui sopra. Se il PC si comporta male, al riavvio scegli la versione precedente."
      fi
    '';
  };

  controlla = pkgs.writeShellApplication {
    name = "controlla-aggiornamenti";
    runtimeInputs = [ pkgs.git pkgs.libnotify ];
    text = ''
      cd "${cartella}" || exit 0
      git fetch -q origin || exit 0
      # niente da fare se sei già aggiornato o hai modifiche tue non caricate
      [ "$(git rev-parse HEAD)" = "$(git rev-parse '@{u}')" ] && exit 0
      git merge-base --is-ancestor HEAD '@{u}' || exit 0
      # il clic sulla notifica esegue l'azione "default" (mako)
      scelta=$(notify-send -a "Aggiornamenti" -t 0 -A default="Aggiorna ora" \
        "Aggiornamento disponibile" "Clicca per scaricarlo e applicarlo")
      if [ "$scelta" = "default" ]; then
        # lo apre Hyprland: il terminale resta aperto anche se questo
        # servizio viene riavviato durante l'aggiornamento
        hyprctl dispatch "hl.dsp.exec_cmd(\"kitty --class aggiornamento -e aggiorna-sistema\")"
      fi
    '';
  };
in
{
  home.packages = [ aggiornaSistema controlla ];

  # Controlla un quarto d'ora dopo l'accesso e poi ogni 6 ore
  systemd.user.services.controlla-aggiornamenti = {
    Unit.Description = "Controlla se c'è un aggiornamento della configurazione";
    Unit.X-RestartIfChanged = false; # non interrompere l'aggiornamento in corso
    Service = {
      Type = "oneshot";
      ExecStart = "${controlla}/bin/controlla-aggiornamenti";
    };
  };
  systemd.user.timers.controlla-aggiornamenti = {
    Unit.Description = "Controllo periodico degli aggiornamenti";
    Timer = {
      OnStartupSec = "15min";
      OnUnitActiveSec = "6h";
    };
    Install.WantedBy = [ "timers.target" ];
  };

  # "Aggiorna il sistema" nella ricerca (SUPER + Spazio)
  xdg.desktopEntries.aggiorna-sistema = {
    name = "Aggiorna il sistema";
    comment = "Scarica la configurazione da GitHub e fa il rebuild";
    exec = "kitty --class aggiornamento -e aggiorna-sistema";
    icon = "system-software-update";
    terminal = false;
  };
}
