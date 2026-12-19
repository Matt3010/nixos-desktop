{ pkgs, imp, ... }:

# Aggiornamenti a mano (SUPER + Spazio → "Aggiorna il sistema") e il
# promemoria quando non aggiorni da un po' (impostazioni.nix).
let
  cartella = "$HOME/nixos-desktop";
  # quando è stato fatto l'ultimo aggiornamento (per il promemoria)
  ultimo = "\${XDG_STATE_HOME:-$HOME/.local/state}/aggiornamenti/ultimo";

  # Scarica le versioni nuove dei pacchetti (flake.lock), le installa con
  # "applica" (sistema/comandi.nix) e salva flake.lock su GitHub. Se
  # l'installazione non riesce, flake.lock torna com'era.
  aggiornaSistema = pkgs.writeShellApplication {
    name = "aggiorna-sistema";
    runtimeInputs = with pkgs; [ git coreutils ];
    text = ''
      cd "${cartella}"
      export GIT_TERMINAL_PROMPT=0
      fine() { echo; echo "$1"; echo "Premere Invio per chiudere."; read -r _ || true; exit 0; }
      giallo() { printf '\e[33m%s\e[0m\n' "$1"; }
      segna() { mkdir -p "$(dirname "${ultimo}")"; date +%s > "${ultimo}"; }

      # modifiche ai file non ancora salvate: verrebbero installate insieme
      # all'aggiornamento, e un loro errore sembrerebbe colpa sua
      if [ -n "$(git status --porcelain -- . ':!flake.lock')" ]; then
        git status --short -- . ':!flake.lock'
        fine "Ci sono modifiche ai file non ancora salvate (qui sopra). Prima installale e salvale (applica, poi salva-config), o annullale; poi riprova."
      fi

      echo "Download delle nuove versioni dei pacchetti…"
      nix flake update || fine "Impossibile scaricare le nuove versioni. Il sistema non è stato modificato."
      # confronto con l'ultimo salvataggio: dopo un aggiornamento interrotto
      # flake.lock nuovo può essere già "aggiunto" a git ma non salvato
      if git diff --quiet HEAD -- flake.lock; then
        segna; fine "Il sistema è già aggiornato."
      fi
      prima=$(readlink -f /run/current-system)
      if ! applica && [ "$(readlink -f /run/current-system)" = "$prima" ]; then
        git restore --source=HEAD --staged --worktree flake.lock
        fine "Aggiornamento non riuscito: le versioni dei pacchetti tornano quelle di prima."
      fi
      segna
      git commit -qm "Aggiornamento pacchetti $(date +%F)" -- flake.lock
      git push -q 2>/dev/null \
        || giallo "Impossibile inviare l'aggiornamento a GitHub: salvato solo sul PC. Riprova più tardi con  salva-config \"aggiornamento\"."

      # kernel o driver nuovi: valgono solo dopo il riavvio
      for f in kernel kernel-modules; do
        if [ "$(readlink -f "/run/booted-system/$f")" != "$(readlink -f "/run/current-system/$f")" ]; then
          echo; giallo "Riavviare il computer per completare l'aggiornamento del kernel e dei driver."
          break
        fi
      done
      fine "Aggiornamento completato."
    '';
  };

  promemoria = pkgs.writeShellApplication {
    name = "promemoria-aggiornamenti";
    runtimeInputs = with pkgs; [ libnotify coreutils ];
    text = ''
      # la prima volta (o se il file è rovinato) parte il conto da adesso
      u=$(cat "${ultimo}" 2>/dev/null || true)
      case "$u" in
        "" | *[!0-9]*) mkdir -p "$(dirname "${ultimo}")"; date +%s > "${ultimo}"; exit 0 ;;
      esac
      giorni=$(( ($(date +%s) - u) / 86400 ))
      [ "$giorni" -ge ${toString imp.aggiornamenti.promemoria} ] || exit 0
      # il clic sulla notifica esegue l'azione "default" (mako)
      scelta=$(timeout 6h notify-send -a "Aggiornamenti" -t 0 -A default="Aggiorna" \
        "Aggiornamenti di sistema" "Ultimo aggiornamento: $giorni giorni fa." || true)
      if [ "$scelta" = "default" ]; then
        hyprctl dispatch "hl.dsp.exec_cmd(\"kitty -e aggiorna-sistema\")"
      fi
    '';
  };
in
{
  home.packages = [ aggiornaSistema promemoria ];

  systemd.user.services.promemoria-aggiornamenti = {
    Unit.Description = "Promemoria degli aggiornamenti";
    Unit.X-RestartIfChanged = false;
    Service = {
      Type = "oneshot";
      ExecStart = "${promemoria}/bin/promemoria-aggiornamenti";
    };
  };
  systemd.user.timers.promemoria-aggiornamenti = {
    Unit.Description = "Promemoria degli aggiornamenti";
    Timer = {
      OnStartupSec = "15min";
      OnUnitActiveSec = "1d";
    };
    Install.WantedBy = [ "timers.target" ];
  };

  xdg.desktopEntries.aggiorna-sistema = {
    name = "Aggiorna il sistema";
    comment = "Scarica e installa gli aggiornamenti del sistema";
    exec = "kitty -e aggiorna-sistema";
    icon = "system-software-update";
    terminal = false;
  };
}
