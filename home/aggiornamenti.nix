{ pkgs, imp, ... }:

# Aggiornamenti a mano: SUPER + Spazio → "Aggiorna il sistema", quando vuoi.
# In un terminale:
#   1. se su GitHub ci sono modifiche nuove alla configurazione te le
#      mostra e chiede se applicarle
#   2. scarica le versioni nuove dei pacchetti e prepara il sistema nuovo,
#      senza installarlo: ti mostra quali programmi cambiano e chiede
#   3. installa (chiede la password) e salva flake.lock su GitHub
# Se qualcosa non va il sistema resta com'era. Se cambia il kernel o il
# driver ti dice di riavviare.
# Se non aggiorni da 2 settimane compare un promemoria.
let
  cartella = "$HOME/nixos-desktop";
  # quando è stato fatto l'ultimo aggiornamento (per il promemoria)
  ultimo = "\${XDG_STATE_HOME:-$HOME/.local/state}/aggiornamenti/ultimo";

  aggiornaSistema = pkgs.writeShellApplication {
    name = "aggiorna-sistema";
    runtimeInputs = with pkgs; [ git nvd coreutils gnused gnugrep ];
    text = ''
      cd "${cartella}"
      fine() { echo; echo "$1"; echo "Premi Invio per chiudere"; read -r _; exit 0; }
      chiedi() { local r; read -rp "$1 [s/N] " r; [ "$r" = s ] || [ "$r" = S ]; }
      giallo() { printf '\e[33m%s\e[0m\n' "$1"; }
      segna() { mkdir -p "$(dirname "${ultimo}")"; date +%s > "${ultimo}"; }

      # --- 1. modifiche alla configurazione arrivate su GitHub
      echo "Controllo GitHub..."
      git fetch -q origin || fine "Non riesco a raggiungere GitHub (rete?): non ho cambiato niente."
      if [ -n "$(git status --porcelain)" ]; then
        giallo "Hai modifiche non salvate nella cartella: verranno applicate anche quelle."
        git status --short
        echo
      fi
      if [ -n "$(git log --oneline 'HEAD..@{u}')" ]; then
        echo "Modifiche nuove su GitHub:"
        git log --format='  %h  %s  (%an, %ar)' 'HEAD..@{u}'
        echo
        echo "File cambiati:"
        git diff --stat=72 'HEAD...@{u}' | sed 's/^/ /'
        if git diff --name-only 'HEAD...@{u}' | grep -qv '^flake\.lock$'; then
          echo
          giallo "⚠ Ci sono modifiche alla configurazione, non solo ai pacchetti."
          giallo "  Se non le hai fatte tu, rispondi n e controlla su GitHub."
        fi
        echo
        chiedi "Applicare queste modifiche?" || fine "Non ho cambiato niente."
        git pull -q --rebase --autostash \
          || { git rebase --abort 2>/dev/null || true; fine "Le modifiche di GitHub vanno in conflitto con le tue: non ho cambiato niente."; }
      fi

      # --- 2. versioni nuove dei pacchetti e sistema nuovo (non installato)
      tmp=$(mktemp -d)
      cp flake.lock "$tmp/flake.lock"
      annulla() { cp "$tmp/flake.lock" flake.lock; fine "$1"; }
      echo "Scarico le versioni nuove dei pacchetti..."
      nix flake update || annulla "Non riesco a scaricare le versioni nuove: il sistema non è cambiato."
      echo "Preparo il sistema nuovo (la prima volta può volerci un po')..."
      (cd "$tmp" && nixos-rebuild build --flake "${cartella}#${imp.hostname}") \
        || annulla "Il sistema nuovo non si prepara (errore qui sopra): il sistema non è cambiato. Riprova tra qualche giorno."

      if [ "$(readlink -f "$tmp/result")" = "$(readlink -f /run/current-system)" ]; then
        if ! git diff --quiet -- flake.lock; then
          git add flake.lock
          git commit -qm "Aggiornamento pacchetti $(date +%F)"
        fi
        git push -q 2>/dev/null || true
        segna
        fine "Il sistema è già aggiornato."
      fi
      echo
      nvd diff /run/current-system "$tmp/result"
      echo
      chiedi "Installare?" || annulla "Non ho installato niente."

      # --- 3. installa e salva
      echo "Installo (serve la password)..."
      sudo nixos-rebuild switch --flake "${cartella}#${imp.hostname}" \
        || annulla "Installazione non riuscita (errore qui sopra): il sistema in uso è quello di prima."
      segna
      if ! git diff --quiet -- flake.lock; then
        git add flake.lock
        git commit -qm "Aggiornamento pacchetti $(date +%F)"
      fi
      git push -q || giallo "Non sono riuscito a salvare su GitHub: riproverà al prossimo aggiornamento."

      # kernel o driver nuovi: valgono solo dopo il riavvio
      for f in kernel kernel-modules; do
        if [ "$(readlink -f "/run/booted-system/$f")" != "$(readlink -f "/run/current-system/$f")" ]; then
          echo; giallo "Riavvia il PC per completare l'aggiornamento (kernel o driver nuovi)."
          break
        fi
      done
      fine "Fatto."
    '';
  };

  promemoria = pkgs.writeShellApplication {
    name = "promemoria-aggiornamenti";
    runtimeInputs = with pkgs; [ libnotify coreutils ];
    text = ''
      # la prima volta parte il conto da adesso
      if [ ! -f "${ultimo}" ]; then
        mkdir -p "$(dirname "${ultimo}")"; date +%s > "${ultimo}"; exit 0
      fi
      giorni=$(( ($(date +%s) - $(cat "${ultimo}")) / 86400 ))
      [ "$giorni" -ge 14 ] || exit 0
      # il clic sulla notifica esegue l'azione "default" (mako)
      scelta=$(timeout 6h notify-send -a "Aggiornamenti" -t 0 -A default="Aggiorna ora" \
        "È ora di aggiornare" "Ultimo aggiornamento $giorni giorni fa. Clicca per aggiornare." || true)
      if [ "$scelta" = "default" ]; then
        hyprctl dispatch "hl.dsp.exec_cmd(\"kitty -e aggiorna-sistema\")"
      fi
    '';
  };
in
{
  home.packages = [ aggiornaSistema promemoria ];

  # Promemoria: controlla un quarto d'ora dopo l'accesso e poi ogni giorno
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

  # "Aggiorna il sistema" nella ricerca (SUPER + Spazio)
  xdg.desktopEntries.aggiorna-sistema = {
    name = "Aggiorna il sistema";
    comment = "Scarica le versioni nuove, ti mostra cosa cambia e aggiorna";
    exec = "kitty -e aggiorna-sistema";
    icon = "system-software-update";
    terminal = false;
  };
}
