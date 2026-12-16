{ pkgs, imp }:

# Il comando "sfondo": prepara lo shader con le scelte e lo fa disegnare da
# glpaper su ogni monitor.
#   sfondo                     avvia lo sfondo (all'accesso, 30-avvio.lua)
#   sfondo onde|nuvole|…|casuale   cambia tema (resta salvato)
#   sfondo temi                elenca i temi (temi.nix)
#   sfondo grana|ordinato      cambia stile dei puntini (resta salvato)
#   sfondo riposo | sveglia    salvaschermo: lo sfondo copre barra e
#                              finestre, e poi le scopre (salvaschermo.nix)
#   sfondo pausa | riprendi    ferma e riprende l'animazione (blocco,
#                              monitor spenti, GameMode)
#   sfondo finestre            ferma lo sfondo dei monitor coperti dalle
#                              finestre, fa ripartire gli altri
#                              (hyprland/30-avvio.lua, quando cambiano)
#   sfondo shader <tema> <stile>   stampa lo shader (login e controllo)
# Valori fissi (grandezza, velocità...): impostazioni.nix, sezione "sfondo".
let
  inherit (pkgs) lib;
  s = imp.sfondo;
  temi = import ./temi.nix;

  # glpaper con due modifiche (glpaper.patch):
  # - l'animazione conta il tempo solo mentre disegna, e con i segnali
  #   USR1/USR2 rallenta fino a fermarsi e riparte piano (2 secondi):
  #   sotto le finestre si ferma così e riparte da dove era, senza salti
  # - nel salvaschermo prende mouse e tastiera, così il tasto o il clic che
  #   lo fa sparire non arriva alla finestra nascosta sotto
  glpaper = pkgs.glpaper.overrideAttrs (vecchio: {
    patches = (vecchio.patches or [ ]) ++ [ ./glpaper.patch ];
  });
  c = imp.colori;
  # numeri con la virgola per lo shader: 4 → 4.000000
  num = x: toString (x * 1.0);
in
pkgs.writeShellApplication {
  name = "sfondo";
  runtimeInputs = with pkgs; [ jq procps coreutils gawk util-linux ];
  text = ''
    stato="''${XDG_STATE_HOME:-$HOME/.local/state}/sfondo"
    run="''${XDG_RUNTIME_DIR:-/tmp}/sfondo"

    numero() {
      case "$1" in
        ${lib.concatStrings (lib.imap0 (i: t: "${t}) echo ${toString i} ;; ") temi)}
        casuale) echo -1 ;;
        *) return 1 ;;
      esac
    }
    colore() {
      awk -v r=$((16#''${1:0:2})) -v g=$((16#''${1:2:2})) -v b=$((16#''${1:4:2})) \
        'BEGIN { printf "vec3(%.3f,%.3f,%.3f)", r/255, g/255, b/255 }'
    }
    # shader <tema> <stile> [secondi già trascorsi] [primo tema del casuale]
    shader() {
      local stile=1
      [ "$2" = ordinato ] && stile=0
      printf '%s\n' "precision highp float;" \
        "#define TEMA $(numero "$1").0" \
        "#define N ${toString (lib.length temi)}.0" \
        "#define STILE $stile.0" \
        "#define PX ${num s.puntini}" \
        "#define VEL ${num s.velocita}" \
        "#define CON ${num s.contrasto}" \
        "#define DURATA ${num s.durata}" \
        "#define TRANS ${num s.transizione}" \
        "#define T0 ''${3:-0.0}" \
        "#define INIZIO ''${4:-0}.0" \
        "#define INK $(colore ${c.testo})" \
        "#define BG $(colore ${c.sfondoScuro})"
      cat ${./puntini.frag}
    }
    # glpaper lo lancia Hyprland, così non dipende da chi ha dato il comando
    monitori() { hyprctl monitors -j | jq -r '.[].name'; }
    # disegna <livello> <monitor> <shader>
    disegna() {
      hyprctl dispatch "hl.dsp.exec_cmd(\"${glpaper}/bin/glpaper -f ${toString s.fps} -l $1 $2 $3\")" >/dev/null
    }
    # Ferma piano lo sfondo dei monitor che hanno almeno una finestra
    # affiancata (o a schermo intero) nel workspace visibile: lì non si
    # vede; fa ripartire piano gli altri. Non fa niente durante il
    # salvaschermo o la pausa.
    finestre() {
      pgrep -f "glpaper .*$run/riposo" >/dev/null && return 0
      [ -e "$run/fermo" ] && return 0
      hyprctl -j monitors | jq -r --argjson c "$(hyprctl -j clients)" -f ${./coperti.jq} |
      while read -r segnale monitor; do
        pkill -"$segnale" -f "glpaper .* $monitor $run/sfondo.frag" || true
      done || true
    }
    # chiude i glpaper che disegnano un file; CONT perché uno fermato da
    # "pausa" non si chiuderebbe finché non riparte
    chiudi() {
      pkill -f "glpaper .*$1" || true
      pkill -CONT -f "glpaper .*$1" || true
    }
    tema=$(cat "$stato/tema" 2>/dev/null || echo ${s.tema})
    stile=$(cat "$stato/stile" 2>/dev/null || echo ${s.stile})

    azione="''${1:-avvia}"
    case "$azione" in
      shader) shader "''${2:-${s.tema}}" "''${3:-${s.stile}}"; exit 0 ;;
      temi) printf '%s\n' ${lib.concatStringsSep " " temi} casuale; exit 0 ;;
    esac

    # un comando alla volta: due "sfondo" insieme lascerebbero glpaper doppi
    mkdir -p "$run"
    exec 9>"$run/blocco"
    flock -w 5 9 || { echo "sfondo: un altro comando è bloccato" >&2; exit 1; }

    if numero "$azione" >/dev/null; then
      mkdir -p "$stato"; echo "$azione" > "$stato/tema"; tema="$azione"; azione=avvia
    elif [ "$azione" = grana ] || [ "$azione" = ordinato ]; then
      mkdir -p "$stato"; echo "$azione" > "$stato/stile"; stile="$azione"; azione=avvia
    fi
    case "$azione" in
      avvia)
        chiudi "$run/"
        rm -f "$run"/*.tempo
        echo $((RANDOM % ${toString (lib.length temi)})) > "$run/primo"
        shader "$tema" "$stile" 0.0 "$(cat "$run/primo")" > "$run/sfondo.frag"
        for m in $(monitori); do disegna background "$m" "$run/sfondo.frag"; done
        sleep 0.5
        # schermo bloccato o spento (es. dopo la sospensione): fermo subito
        if [ -e "$run/fermo" ]; then
          pkill -STOP -f "glpaper .*$run/sfondo.frag" || true
        else
          finestre
        fi ;;
      riposo)
        pgrep -f "glpaper .*$run/riposo" >/dev/null && exit 0
        for m in $(monitori); do
          # riparte dal punto in cui è lo sfondo di quel monitor (glpaper
          # lo scrive nel file .tempo), così il passaggio non si vede
          trascorsi=$(grep -Exs '[0-9]+\.[0-9]+' "$run/sfondo.frag.$m.tempo" || echo 0.0)
          shader "$tema" "$stile" "$trascorsi" "$(cat "$run/primo")" > "$run/riposo-$m.frag"
          disegna overlay "$m" "$run/riposo-$m.frag"
        done
        # lo sfondo sotto non si vede: si ferma finché non torni
        pkill -STOP -f "glpaper .*$run/sfondo.frag" || true ;;
      sveglia)
        chiudi "$run/riposo"
        pkill -CONT -f "glpaper .*$run/sfondo.frag" || true
        finestre ;;
      pausa) touch "$run/fermo"; pkill -STOP -x glpaper || true ;;
      riprendi)
        rm -f "$run/fermo"
        pkill -CONT -x glpaper || true
        finestre ;;
      finestre) finestre ;;
      *) echo "uso: sfondo [${lib.concatStringsSep "|" temi}|casuale|grana|ordinato|temi|finestre]" >&2; exit 1 ;;
    esac
  '';
}
