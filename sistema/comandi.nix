{ pkgs, imp, ... }:

# Comandi per gestire la configurazione, da lanciare nel terminale:
#   applica              installa le modifiche fatte ai file
#   cerca-app <nome>     trova il nome esatto di un programma per app.nix
#   salva-config "cosa"  salva le modifiche su GitHub
# "Applica le modifiche" c'è anche nella ricerca (SUPER + Spazio).
let
  cartella = "$HOME/nixos-desktop";
  giallo = ''giallo() { printf '\e[33m%s\e[0m\n' "$1"; }'';

  applica = pkgs.writeShellApplication {
    name = "applica";
    runtimeInputs = with pkgs; [ git coreutils gnugrep gnused lua5_4 ];
    text = ''
      ${giallo}
      # --attendi: a fine lavoro aspetta Invio (aperto dalla ricerca, la
      # finestra non si chiude prima che tu abbia letto)
      # shellcheck disable=SC2329 # la chiama trap, qui sotto
      attendi() { if [ "''${1:-}" = --attendi ]; then echo; read -rp "Premere Invio per chiudere." _ || true; fi; }
      log=$(mktemp)
      # prima di tutto: anche se qui sotto qualcosa va storto, la finestra
      # aspetta che tu legga
      trap 'rm -f "$log"; attendi "$@"' EXIT
      cd "${cartella}"
      # i file nuovi vanno aggiunti a git: altrimenti per NixOS non esistono
      git add -A
      # un errore nei file di Hyprland si vedrebbe solo dopo l'installazione
      if ! errori=$(luac -p desktop/hyprland/*.lua 2>&1); then
        giallo "Modifiche non installate: errore di scrittura nei file di Hyprland."
        echo "''${errori//luac: /}"
        exit 1
      fi
      echo "Installazione delle modifiche (è richiesta la password)…"
      prima=$(readlink -f /run/current-system)
      if sudo nixos-rebuild switch --flake "${cartella}#${imp.hostname}" 2>&1 | tee "$log"; then
        # se l'installazione ha riavviato polkit, l'agente delle password
        # resta collegato a quello vecchio e la finestra della password non
        # compare più: si ricollega
        systemctl --user restart hyprpolkitagent 2>/dev/null || true
        echo
        echo "Modifiche installate."
        echo "Per salvarle su GitHub:  salva-config \"cosa hai cambiato\""
      elif [ "$(readlink -f /run/current-system)" != "$prima" ]; then
        # il sistema nuovo è attivo (e sarà quello al prossimo avvio), ma
        # qualche servizio non è ripartito
        systemctl --user restart hyprpolkitagent 2>/dev/null || true
        echo
        giallo "Modifiche installate, ma alcuni servizi non sono ripartiti."
        giallo "Quali: le righe \"Failed\" o \"failed\" qui sopra; dopo un riavvio del PC di solito si sistemano."
        exit 1
      else
        echo
        giallo "Modifiche non installate: il sistema in uso è quello di prima."
        # dove guardare: la riga "at <file>:<riga>:<colonna>" dopo l'errore
        dove=$(grep -oE "at ${cartella}/[^:]+:[0-9]+" "$log" | tail -1 \
          | sed -E "s|^at ${cartella}/||; s|:([0-9]+)$|, riga \1|" || true)
        [ -z "$dove" ] || giallo "Errore in: $dove"
        if grep -q "undefined variable" "$log"; then
          giallo "Un nome non esiste: se è un programma, controlla il nome esatto con  cerca-app"
        elif grep -q "syntax error" "$log"; then
          giallo "Errore di scrittura: manca o avanza una parentesi, un ; o le virgolette"
        else
          giallo "La spiegazione è nelle righe \"error:\" qui sopra."
        fi
        exit 1
      fi
    '';
  };

  cercaApp = pkgs.writeShellApplication {
    name = "cerca-app";
    runtimeInputs = with pkgs; [ jq flatpak coreutils util-linux gnused ];
    text = ''
      ${giallo}
      if [ $# -eq 0 ]; then echo "uso: cerca-app <nome>   (es. cerca-app gimp)"; exit 1; fi
      echo "Ricerca tra i pacchetti (la prima volta può richiedere un minuto)…"
      echo
      giallo "Pacchetti: il nome a sinistra va in una delle liste di app.nix"
      # in cima il nome esatto, poi quelli che cominciano con la parola
      # cercata, poi quelli che la contengono, poi il resto (trovati nella
      # descrizione); a parità, i nomi più corti
      risultati=$(mktemp)
      trap 'rm -f "$risultati"' EXIT
      # nix search vuole espressioni regolari: simboli come in "c++" si
      # cercano così come sono
      parole=()
      # shellcheck disable=SC2001 # i caratteri da proteggere sono tanti: con sed è più chiaro
      for p in "$@"; do parole+=("$(sed 's/[][\.*^$+?(){}|]/\\&/g' <<<"$p")"); done
      nix search --inputs-from "${cartella}" nixpkgs "''${parole[@]}" --json 2>/dev/null \
        | jq -r --arg q "$(tr '[:upper:]' '[:lower:]' <<<"$1")" '
            [ to_entries[] | (.key | sub("^legacyPackages\\.[^.]+\\."; "")) as $n
              | ($n | ascii_downcase) as $l
              | { n: $n, d: (.value.description // ""),
                  p: (if $l == $q then 0 elif ($l | startswith($q)) then 1
                      elif ($l | contains($q)) then 2 else 3 end) } ]
            | sort_by(.p, (.n | length)) | .[] | "\(.n)\t\(.d)"' > "$risultati" || true
      totale=$(wc -l < "$risultati")
      if [ "$totale" -eq 0 ]; then
        echo "Nessun pacchetto trovato."
      else
        head -20 "$risultati" | column -t -s "$(printf '\t')"
        [ "$totale" -le 20 ] || echo "… e altri $((totale - 20)): scrivi un nome più preciso per vederli."
      fi
      echo
      giallo "Flathub: l'ID va nella lista \"flathub\" di app.nix (solo se non c'è sopra)"
      flatpak search "$@" --columns=application,description 2>/dev/null | awk '!visti[$1]++' | head -10 || true
    '';
  };

  salvaConfig = pkgs.writeShellApplication {
    name = "salva-config";
    runtimeInputs = with pkgs; [ git gnugrep ];
    text = ''
      if [ -z "$*" ]; then echo "uso: salva-config \"cosa hai cambiato\""; exit 1; fi
      cd "${cartella}"
      git add -A
      if [ -n "$(git status --porcelain)" ]; then
        git commit -q -m "$*"
        echo "Salvato sul PC."
      else
        echo "Niente di nuovo da salvare sul PC."
      fi
      # invia a GitHub anche i salvataggi di prima rimasti sul PC
      if errore=$(GIT_TERMINAL_PROMPT=0 git push -q 2>&1); then
        echo "Inviato a GitHub."
      else
        echo "Non inviato a GitHub. Il motivo (in inglese):"
        echo "$errore"
        if grep -q -E 'rejected|fetch first|non-fast-forward' <<<"$errore"; then
          # su GitHub c'è un salvataggio che il PC non ha (es. fatto dal sito)
          echo "Su GitHub ci sono modifiche che il PC non ha: prima prendile con"
          echo "  git -C ${cartella} pull --rebase"
          echo "poi rilancia  salva-config"
        else
          echo "Se è la rete, riprova più tardi con:  git -C ${cartella} push"
        fi
        exit 1
      fi
    '';
  };
in
{
  home.packages = [ applica cercaApp salvaConfig ];

  xdg.desktopEntries.applica = {
    name = "Applica le modifiche";
    comment = "Installa le modifiche fatte alla configurazione";
    exec = "kitty -e applica --attendi";
    icon = "system-software-install";
    terminal = false;
  };
}
