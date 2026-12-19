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
#                              monitor spenti)
#   sfondo finestre            ferma lo sfondo dei monitor coperti dalle
#                              finestre, fa ripartire gli altri
#                              (hyprland/30-avvio.lua, quando cambiano)
#   sfondo controlla           lo fa ripartire se su un monitor non c'è o
#                              è rimasto nero (ogni minuto, default.nix)
#   sfondo shader <tema> <stile> [posto]  stampa lo shader (login e controllo)
#   sfondo monitori                una riga per monitor: nome e posto nello sfondo
# Valori fissi (grandezza, velocità...): impostazioni.nix, sezione "sfondo".
let
  inherit (pkgs) lib;
  s = imp.sfondo;
  temi = import ./temi.nix;
  # il monitor principale (impostazioni.nix, monitor), con un errore chiaro
  # se il numero non c'è nell'elenco (es. tolto un monitor)
  m = imp.monitor;
  principale =
    if m.principale >= 1 && m.principale <= lib.length m.elenco
    then builtins.elemAt m.elenco (m.principale - 1)
    else throw "impostazioni.nix: monitor.principale è ${toString m.principale}, ma nell'elenco ci sono ${toString (lib.length m.elenco)} monitor. Metti un numero da 1 a ${toString (lib.length m.elenco)}.";

  # glpaper con due modifiche (glpaper.patch):
  # - l'animazione conta il tempo solo mentre disegna, e con i segnali
  #   USR1/USR2 rallenta fino a fermarsi e riparte piano (2 secondi):
  #   sotto le finestre si ferma così e riparte da dove era, senza salti
  # - nel salvaschermo prende mouse e tastiera, così il tasto o il clic che
  #   lo fa sparire non arriva alla finestra nascosta sotto
  # - se Hyprland gli toglie la superficie (es. il monitor si riconfigura
  #   all'avvio), glpaper si chiude invece di restare acceso senza disegnare
  #   (monitor nero): così "sfondo controlla" se ne accorge e lo fa ripartire
  glpaper = pkgs.glpaper.overrideAttrs (vecchio: {
    patches = (vecchio.patches or [ ]) ++ [ ./glpaper.patch ];
    postPatch = (vecchio.postPatch or "") + ''
      substituteInPlace src/paper.c \
        --replace-fail "static void nop() {}" "static void nop() {}
      static void superficie_chiusa() { fprintf(stderr, \"glpaper: superficie chiusa, esco\\n\"); exit(0); }" \
        --replace-fail ".closed = nop," ".closed = superficie_chiusa,"
    '';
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
    #        ["x y larghezza altezza": posto del monitor nel desktop intero]
    shader() {
      local stile=1 ox oy tw th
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
      if [ -n "''${5:-}" ]; then
        read -r ox oy tw th cx cy pw ph <<<"$5"
        printf '%s\n' "#define OFF vec2($ox.0, $oy.0)" "#define TOT vec2($tw.0, $th.0)" \
          "#define CEN (vec2($cx.0, $cy.0) / TOT.y)" "#define MA ($pw.0 / $ph.0)"
      fi
      cat ${./puntini.frag}
    }
    # monitori: una riga per monitor, "nome x y L A cx cy l a":
    # x e y del monitor nel desktop (dal basso a sinistra, come lo shader),
    # L e A la grandezza di tutto il desktop, cx cy il centro del monitor
    # principale (impostazioni.nix, monitor; o il primo se manca), l e a la sua
    # grandezza. Così i monitor disegnano pezzi di un unico sfondo.
    monitori() {
      hyprctl monitors -j | jq -r --arg p "${principale}" '(map(.x) | min) as $x0 | (map(.y) | min) as $y0
        | (map(.x + .width) | max) as $x1 | (map(.y + .height) | max) as $y1
        | ((map(select(.description == $p)) | first) // .[0]) as $m
        | ((($m.x - $x0) + $m.width / 2) | floor) as $cx | (($y1 - $m.y - $m.height / 2) | floor) as $cy
        | .[] | "\(.name) \(.x - $x0) \($y1 - .y - .height) \($x1 - $x0) \($y1 - $y0) \($cx) \($cy) \($m.width) \($m.height)"'
    }
    # glpaper lo lancia Hyprland, così non dipende da chi ha dato il comando
    # disegna <livello> <monitor> <shader>
    disegna() {
      hyprctl dispatch "hl.dsp.exec_cmd(\"${glpaper}/bin/glpaper -f ${toString s.fps} -l $1 $2 $3\")" >/dev/null
    }
    # Ferma piano lo sfondo quando tutti i monitor hanno almeno una finestra
    # affiancata (o a schermo intero) nel workspace visibile: non si vede;
    # altrimenti lo fa ripartire piano. Tutti i monitor insieme, così i
    # pezzi dello sfondo restano allo stesso punto e combaciano. Non fa
    # niente durante il salvaschermo o la pausa.
    finestre() {
      pgrep -f "glpaper .*$run/riposo" >/dev/null && return 0
      [ -e "$run/fermo" ] && return 0
      local segnale=USR1
      if hyprctl -j monitors | jq -r --argjson c "$(hyprctl -j clients)" -f ${./coperti.jq} | grep -q '^USR2'; then
        segnale=USR2
      fi
      pkill -"$segnale" -f "glpaper .*$run/sfondo-" || true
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
      shader) shader "''${2:-${s.tema}}" "''${3:-${s.stile}}" "" "" "''${4:-}"; exit 0 ;;
      monitori) monitori; exit 0 ;;
      temi) printf '%s\n' ${lib.concatStringsSep " " temi} casuale; exit 0 ;;
    esac

    # un comando alla volta: due "sfondo" insieme lascerebbero glpaper doppi
    mkdir -p "$run"
    exec 9>"$run/blocco"
    flock -w 5 9 || { echo "sfondo: un altro comando è bloccato" >&2; exit 1; }

    # controlla: su un monitor manca glpaper, oppure è rimasto indietro di
    # più di 10 secondi (bloccato: i monitor vanno sempre insieme) e lì lo
    # sfondo si vede (nessuna finestra affiancata sopra, come per
    # "finestre"). Allora riparte tutto, al massimo una volta ogni 10
    # minuti: se il guasto resta non riparte all'infinito. Altrimenti
    # ridà il segnale giusto (riparti o fermati), se uno si fosse perso.
    # Non durante pausa e riposo.
    if [ "$azione" = controlla ]; then
      [ -e "$run/fermo" ] && exit 0
      pgrep -f "glpaper .*$run/riposo" >/dev/null && exit 0
      massimo=$(cat "$run"/sfondo-*.tempo 2>/dev/null | grep -Ex '[0-9]+\.[0-9]+' | sort -g | tail -n1 || true)
      visibili=$(hyprctl -j monitors | jq -r --argjson c "$(hyprctl -j clients)" -f ${./coperti.jq} | awk '$1 == "USR2" { print $2 }')
      guasto=""
      while read -r m _; do
        if ! pgrep -f "glpaper .*$run/sfondo-$m.frag" >/dev/null; then
          guasto="$m: glpaper non c'è"; break
        fi
        grep -qx "$m" <<<"$visibili" || continue
        t=$(cat "$run/sfondo-$m.frag.$m.tempo" 2>/dev/null || echo 0)
        if awk -v t="''${t:-0}" -v x="''${massimo:-0}" 'BEGIN { exit !(x - t > 10) }'; then
          guasto="$m: fermo a $t secondi, l'altro a $massimo"; break
        fi
      done < <(monitori)
      if [ -z "$guasto" ]; then
        finestre; exit 0
      fi
      if [ -n "$(find "$run/ripartito" -mmin -10 2>/dev/null)" ]; then
        echo "sfondo: guasto ($guasto), ma è già ripartito da poco: aspetto" >&2
        exit 0
      fi
      echo "sfondo: riparte ($guasto)" >&2
      touch "$run/ripartito"
      azione=avvia
    fi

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
        # un file per monitor: stesso tema e stesso tempo, ognuno col suo
        # pezzo del desktop
        monitori | while read -r m posto; do
          shader "$tema" "$stile" 0.0 "$(cat "$run/primo")" "$posto" > "$run/sfondo-$m.frag"
          disegna background "$m" "$run/sfondo-$m.frag"
        done
        sleep 0.5
        # schermo bloccato o spento (es. dopo la sospensione): fermo subito
        if [ -e "$run/fermo" ]; then
          pkill -STOP -f "glpaper .*$run/sfondo-" || true
        else
          finestre
        fi ;;
      riposo)
        pgrep -f "glpaper .*$run/riposo" >/dev/null && exit 0
        # schermo bloccato: il salvaschermo non si vedrebbe, sotto la
        # schermata della password
        [ -e "$run/fermo" ] && exit 0
        # riparte dal punto in cui è lo sfondo (glpaper lo scrive nel file
        # .tempo; i monitor sono allo stesso punto), così il passaggio non
        # si vede
        trascorsi=$(cat "$run"/sfondo-*.tempo 2>/dev/null | grep -Ex '[0-9]+\.[0-9]+' | sort -g | tail -n1 || true)
        monitori | while read -r m posto; do
          shader "$tema" "$stile" "''${trascorsi:-0.0}" "$(cat "$run/primo")" "$posto" > "$run/riposo-$m.frag"
          disegna overlay "$m" "$run/riposo-$m.frag"
        done
        # lo sfondo sotto non si vede: si ferma finché non torni
        pkill -STOP -f "glpaper .*$run/sfondo-" || true ;;
      sveglia)
        chiudi "$run/riposo"
        # schermo bloccato: lo sfondo resta fermo, riparte allo sblocco
        [ -e "$run/fermo" ] && exit 0
        pkill -CONT -f "glpaper .*$run/sfondo-" || true
        finestre ;;
      pausa) touch "$run/fermo"; pkill -STOP -x glpaper || true ;;
      riprendi)
        rm -f "$run/fermo"
        pkill -CONT -x glpaper || true
        finestre ;;
      finestre) finestre ;;
      *) echo "uso: sfondo [${lib.concatStringsSep "|" temi}|casuale|grana|ordinato|temi|finestre|controlla]" >&2; exit 1 ;;
    esac
  '';
}
