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
# Se non aggiorni da 2 settimane compare un promemoria (impostazioni.nix).
let
  cartella = "$HOME/nixos-desktop";
  # quando è stato fatto l'ultimo aggiornamento (per il promemoria)
  ultimo = "\${XDG_STATE_HOME:-$HOME/.local/state}/aggiornamenti/ultimo";

  aggiornaSistema = pkgs.writeShellApplication {
    name = "aggiorna-sistema";
    runtimeInputs = with pkgs; [ git nvd coreutils gnused gnugrep ];
    text = ''
      cd "${cartella}"
      # niente domande di git (es. nome utente per GitHub) né pager
      export GIT_TERMINAL_PROMPT=0 GIT_PAGER=cat
      fine() { echo; echo "$1"; echo "Premi Invio per chiudere"; read -r _ || true; exit 0; }
      chiedi() { local r=""; read -rp "$1 [s/N] " r || true; [ "$r" = s ] || [ "$r" = S ]; }
      giallo() { printf '\e[33m%s\e[0m\n' "$1"; }
      # testo che arriva da GitHub, senza caratteri di controllo (che
      # potrebbero nascondere righe o falsare i colori)
      pulito() { tr -d '\000-\010\013-\037\177'; }
      segna() { mkdir -p "$(dirname "${ultimo}")"; date +%s > "${ultimo}"; }
      # salva su GitHub solo flake.lock (gli altri file restano come sono)
      salva() {
        if ! git diff --quiet -- flake.lock; then
          git commit -qm "Aggiornamento pacchetti $(date +%F)" -- flake.lock
        fi
        git push -q 2>/dev/null \
          || giallo "Non sono riuscito a salvare su GitHub (manca la chiave SSH?): riproverà al prossimo aggiornamento."
      }

      # Se la finestra si chiude o qualcosa va storto prima della fine,
      # flake.lock torna com'era (a meno che il sistema nuovo sia già
      # installato) e i file temporanei si cancellano.
      tmp=$(mktemp -d)
      riuscito=0 salvato=0 nuovoSistema=""
      # shellcheck disable=SC2329 # la chiama trap, qui sotto
      pulizia() {
        if [ "$riuscito" = 0 ] && [ "$salvato" = 1 ] \
          && [ "$(readlink -f /run/current-system)" != "$nuovoSistema" ]; then
          cp "$tmp/flake.lock" flake.lock
        fi
        rm -rf "$tmp"
      }
      trap pulizia EXIT
      trap 'exit 1' HUP INT TERM

      # --- 1. modifiche alla configurazione arrivate su GitHub
      echo "Controllo GitHub..."
      git fetch -q origin || fine "Non riesco a raggiungere GitHub (rete?): non ho cambiato niente."
      # da qui si usa solo questa versione, anche se su GitHub ne arriva un'altra
      remoto=$(git rev-parse '@{u}')
      if [ -n "$(git status --porcelain)" ]; then
        giallo "Hai modifiche non salvate nella cartella: verranno applicate anche quelle."
        git status --short
        echo
      fi
      if [ -n "$(git log --oneline "HEAD..$remoto")" ]; then
        echo "Modifiche nuove su GitHub:"
        git log --format='  %h  %s  (%ar)' "HEAD..$remoto" | pulito
        echo
        echo "File cambiati:"
        git diff --stat=72 "HEAD...$remoto" | pulito | sed 's/^/ /'
        echo
        if git diff --name-only "HEAD...$remoto" | grep -qv '^flake\.lock$'; then
          giallo "⚠ Cambia la configurazione, non solo le versioni dei pacchetti."
        else
          giallo "⚠ Cambiano solo le versioni dei pacchetti (flake.lock)."
        fi
        giallo "  Se non hai fatto tu queste modifiche, rispondi n e controlla su GitHub."
        echo
        chiedi "Applicare queste modifiche?" || fine "Non ho cambiato niente."
        git rebase -q --autostash "$remoto" \
          || { git rebase --abort 2>/dev/null || true; fine "Le modifiche di GitHub vanno in conflitto con le tue: non ho cambiato niente."; }
      fi

      # --- 2. versioni nuove dei pacchetti e sistema nuovo (non installato)
      cp flake.lock "$tmp/flake.lock"
      salvato=1
      prepara() { (cd "$tmp" && nixos-rebuild build --flake "${cartella}#${imp.hostname}"); }
      echo "Scarico le versioni nuove dei pacchetti..."
      nix flake update || fine "Non riesco a scaricare le versioni nuove: il sistema non è cambiato."
      echo "Preparo il sistema nuovo (la prima volta può volerci un po')..."
      if ! prepara; then
        # se si è rotto solo nixpkgs-unstable (da cui arriva Claude Code),
        # il resto si aggiorna lo stesso
        echo
        giallo "Riprovo aggiornando tutto tranne Claude Code..."
        cp "$tmp/flake.lock" flake.lock
        nix flake update nixpkgs home-manager || fine "Non riesco a scaricare le versioni nuove: il sistema non è cambiato."
        prepara || fine "Il sistema nuovo non si prepara (errore qui sopra): il sistema non è cambiato. Riprova tra qualche giorno."
      fi
      nuovoSistema=$(readlink -f "$tmp/result")
      if [ "$nuovoSistema" = "$(readlink -f /run/current-system)" ]; then
        riuscito=1; salva; segna
        fine "Il sistema è già aggiornato."
      fi
      echo
      nvd diff /run/current-system "$nuovoSistema"
      echo
      chiedi "Installare?" || fine "Non ho installato niente."

      # --- 3. installa esattamente il sistema mostrato, e salva
      echo "Installo (serve la password)..."
      if ! sudo nixos-rebuild switch --store-path "$nuovoSistema"; then
        if [ "$(readlink -f /run/current-system)" = "$nuovoSistema" ]; then
          riuscito=1; salva; segna
          fine "Installato, ma qualche servizio non è ripartito (errore qui sopra). Se qualcosa non va, riavvia il PC."
        fi
        fine "Installazione non riuscita (errore qui sopra): il sistema in uso è quello di prima."
      fi
      riuscito=1
      segna
      salva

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
      [ "$giorni" -ge ${toString imp.aggiornamenti.promemoria} ] || exit 0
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
