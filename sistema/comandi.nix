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
    runtimeInputs = with pkgs; [ git coreutils gnugrep gnused ];
    text = ''
      ${giallo}
      # --attendi: a fine lavoro aspetta Invio (aperto dalla ricerca, la
      # finestra non si chiude prima che tu abbia letto)
      # shellcheck disable=SC2329 # la chiama trap, qui sotto
      attendi() { if [ "''${1:-}" = --attendi ]; then echo; read -rp "Premere Invio per chiudere." _ || true; fi; }
      cd "${cartella}"
      # i file nuovi vanno aggiunti a git: altrimenti per NixOS non esistono
      git add -A
      log=$(mktemp)
      trap 'rm -f "$log"; attendi "$@"' EXIT
      echo "Installazione delle modifiche (è richiesta la password)…"
      if sudo nixos-rebuild switch --flake "${cartella}#${imp.hostname}" 2>&1 | tee "$log"; then
        # se l'installazione ha riavviato polkit, l'agente delle password
        # resta collegato a quello vecchio: si ricollega
        systemctl --user restart hyprpolkitagent 2>/dev/null || true
        echo
        echo "Modifiche installate."
        echo "Per salvarle su GitHub:  salva-config \"cosa hai cambiato\""
      else
        echo
        giallo "Modifiche non installate: il sistema in uso è quello di prima."
        # dove guardare: la riga "at <file>:<riga>:<colonna>" dopo l'errore
        dove=$(grep -oE "at ${cartella}/[^:]+:[0-9]+" "$log" | tail -1 \
          | sed -E "s|^at ${cartella}/||; s|:([0-9]+)$|, riga \1|" || true)
        [ -z "$dove" ] || giallo "Errore in: $dove"
        # i casi più comuni, spiegati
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
    runtimeInputs = with pkgs; [ jq flatpak coreutils util-linux ];
    text = ''
      ${giallo}
      if [ $# -eq 0 ]; then echo "uso: cerca-app <nome>   (es. cerca-app gimp)"; exit 1; fi
      echo "Ricerca tra i pacchetti (la prima volta può richiedere un minuto)…"
      echo
      giallo "Pacchetti: il nome a sinistra va in una delle liste di app.nix"
      nix search --inputs-from "${cartella}" nixpkgs "$@" --json 2>/dev/null \
        | jq -r 'to_entries[] | "\(.key | sub("^legacyPackages\\.[^.]+\\."; ""))\t\(.value.description)"' \
        | head -20 | column -t -s "$(printf '\t')" || true
      echo
      giallo "Flathub: l'ID va nella lista \"flathub\" di app.nix (solo se non c'è sopra)"
      flatpak search "$@" --columns=application,description 2>/dev/null | head -10 || true
    '';
  };

  salvaConfig = pkgs.writeShellApplication {
    name = "salva-config";
    runtimeInputs = with pkgs; [ git ];
    text = ''
      if [ $# -eq 0 ]; then echo "uso: salva-config \"cosa hai cambiato\""; exit 1; fi
      cd "${cartella}"
      git add -A
      git commit -m "$*"
      git push || echo "Salvato sul PC; non inviato a GitHub (rete o chiave SSH): riprova più tardi con  git push"
    '';
  };
in
{
  home.packages = [ applica cercaApp salvaConfig ];

  # "Applica le modifiche" nella ricerca (SUPER + Spazio)
  xdg.desktopEntries.applica = {
    name = "Applica le modifiche";
    comment = "Installa le modifiche fatte alla configurazione";
    exec = "kitty -e applica --attendi";
    icon = "system-software-install";
    terminal = false;
  };
}
