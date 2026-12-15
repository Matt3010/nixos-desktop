{ pkgs, imp }:

# Il comando "sfondo": prepara lo shader con le scelte e lo fa disegnare da
# glpaper su ogni monitor.
#   sfondo                     avvia lo sfondo (all'accesso, 30-avvio.lua)
#   sfondo onde|nuvole|…|casuale   cambia tema (resta salvato)
#   sfondo grana|ordinato      cambia stile dei puntini (resta salvato)
#   sfondo riposo | sveglia    salvaschermo: lo sfondo copre barra e
#                              finestre, e poi le scopre (salvaschermo.nix)
#   sfondo pausa | riprendi    ferma e riprende l'animazione (GameMode)
#   sfondo shader <tema> <stile>   stampa lo shader (login e controllo)
# Valori fissi (grandezza, velocità...): impostazioni.nix, sezione "sfondo".
let
  s = imp.sfondo;
  c = imp.colori;
  # numeri con la virgola per lo shader: 4 → 4.000000
  num = x: toString (x * 1.0);
in
pkgs.writeShellApplication {
  name = "sfondo";
  runtimeInputs = with pkgs; [ glpaper jq procps coreutils gawk ];
  text = ''
    stato="''${XDG_STATE_HOME:-$HOME/.local/state}/sfondo"
    run="''${XDG_RUNTIME_DIR:-/tmp}/sfondo"

    numero() {
      case "$1" in
        onde) echo 0 ;; nuvole) echo 1 ;; cerchi) echo 2 ;; mappa) echo 3 ;;
        plasma) echo 4 ;; dune) echo 5 ;; vortice) echo 6 ;; aurora) echo 7 ;;
        celle) echo 8 ;; gocce) echo 9 ;; casuale) echo -1 ;;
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
    disegna() {
      for monitor in $(hyprctl monitors -j | jq -r '.[].name'); do
        hyprctl dispatch "hl.dsp.exec_cmd(\"glpaper -f ${toString s.fps} -l $1 $monitor $2\")" >/dev/null
      done
    }
    tema=$(cat "$stato/tema" 2>/dev/null || echo ${s.tema})
    stile=$(cat "$stato/stile" 2>/dev/null || echo ${s.stile})

    azione="''${1:-avvia}"
    if numero "$azione" >/dev/null; then
      mkdir -p "$stato"; echo "$azione" > "$stato/tema"; exec "$0" avvia
    fi
    case "$azione" in
      grana|ordinato)
        mkdir -p "$stato"; echo "$azione" > "$stato/stile"; exec "$0" avvia ;;
      avvia)
        mkdir -p "$run"
        pkill -f "glpaper .*$run/" || true
        date +%s.%N > "$run/inizio"
        echo $((RANDOM % 10)) > "$run/primo"
        shader "$tema" "$stile" 0.0 "$(cat "$run/primo")" > "$run/sfondo.frag"
        disegna background "$run/sfondo.frag" ;;
      riposo)
        pgrep -f "glpaper .*$run/riposo.frag" >/dev/null && exit 0
        # riparte dal punto in cui è lo sfondo, così il passaggio non si vede
        trascorsi=$(awk -v a="$(cat "$run/inizio")" -v b="$(date +%s.%N)" 'BEGIN { printf "%.2f", b - a }')
        shader "$tema" "$stile" "$trascorsi" "$(cat "$run/primo")" > "$run/riposo.frag"
        disegna overlay "$run/riposo.frag" ;;
      sveglia) pkill -f "glpaper .*$run/riposo.frag" || true ;;
      pausa) pkill -STOP -x glpaper || true ;;
      riprendi) pkill -CONT -x glpaper || true ;;
      shader) shader "''${2:-${s.tema}}" "''${3:-${s.stile}}" ;;
      *) echo "uso: sfondo [onde|nuvole|cerchi|mappa|plasma|dune|vortice|aurora|celle|gocce|casuale|grana|ordinato]" >&2; exit 1 ;;
    esac
  '';
}
