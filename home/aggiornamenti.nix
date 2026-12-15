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
      echo "Scarico la configurazione..."
      git pull --ff-only
      echo "Applico (serve la password)..."
      if sudo nixos-rebuild switch --flake ".#${imp.hostname}"; then
        echo; echo "Fatto. Se qualcosa non va, al riavvio scegli la versione precedente."
      else
        echo; echo "Qualcosa non è andato: il sistema è rimasto com'era."
      fi
      echo "Premi Invio per chiudere"; read -r _
    '';
  };

  controlla = pkgs.writeShellApplication {
    name = "controlla-aggiornamenti";
    runtimeInputs = [ pkgs.git pkgs.libnotify pkgs.kitty ];
    text = ''
      cd "${cartella}" || exit 0
      git fetch -q origin || exit 0
      # niente da fare se sei già aggiornato o hai modifiche tue non caricate
      [ "$(git rev-parse HEAD)" = "$(git rev-parse '@{u}')" ] && exit 0
      git merge-base --is-ancestor HEAD '@{u}' || exit 0
      scelta=$(notify-send -a "Aggiornamenti" -t 0 -A aggiorna="Aggiorna ora" \
        "Aggiornamento disponibile" "Clicca per scaricarlo e applicarlo")
      if [ "$scelta" = "aggiorna" ]; then
        kitty --class aggiornamento -e aggiorna-sistema
      fi
    '';
  };
in
{
  home.packages = [ aggiornaSistema controlla ];

  # Controlla un quarto d'ora dopo l'accesso e poi ogni 6 ore
  systemd.user.services.controlla-aggiornamenti = {
    Unit.Description = "Controlla se c'è un aggiornamento della configurazione";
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
