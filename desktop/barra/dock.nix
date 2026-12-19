{ pkgs, lib, osConfig, ... }:

# Dock al centro della barra; le app si scelgono in app.nix (app.dock).
# Clic: apre l'app, passa alla sua finestra o la riporta se è ridotta.
# Clic destro: apre sempre una finestra nuova.
# Le finestre ridotte di app che non sono nel dock si vedono a sinistra
# nella barra (󰖰 e il numero), solo quando ce ne sono.
# Colori e spaziature: sezione "dock" in stile.css.
let
  # le app di app.nix, numerate; la classe, se manca, è il comando
  app = lib.imap1 (i: a: a // { id = toString i; classe = a.classe or a.comando; }) osConfig.app.dock;

  # segnale per la barra, mandato da hyprland/30-avvio.lua
  segnale = 10;

  # le classi del dock, in minuscolo, per riconoscere le altre app
  classiDock = builtins.toJSON (map (a: lib.toLower a.classe) app);

  dock = pkgs.writeShellApplication {
    name = "dock";
    runtimeInputs = with pkgs; [ jq coreutils gnugrep util-linux ];
    text = ''
      # dock stato <classe> <simbolo> <tooltip> <nome> <comando>  → icona (JSON)
      # dock apri  <classe> <comando>         → apre, passa o riporta l'app
      # dock riduci                           → nasconde la finestra attiva
      # dock ridotte                          → icona delle altre ridotte (JSON)
      # dock riporta                          → riporta l'ultima delle altre
      run="''${XDG_RUNTIME_DIR:-/tmp}"
      # dove erano le finestre ridotte: "indirizzo workspace" per riga
      elenco="$run/ridotte"
      azione="$1"; classe="''${2:-}"; c="''${classe,,}"
      finestre() { hyprctl clients -j 2>/dev/null; }
      # toglie dall'elenco la riga di una finestra (una sola riga per
      # finestra: Hyprland riusa gli indirizzi delle finestre chiuse)
      dimentica() {
        grep -v "^$1 " "$elenco" > "$elenco.nuovo" 2>/dev/null || true
        mv -f "$elenco.nuovo" "$elenco"
      }
      # un comando alla volta sull'elenco (stato e ridotte lo leggono soltanto)
      case "$azione" in apri|riduci|riporta) exec 8>"$elenco.blocco"; flock -w 2 8 || true ;; esac

      # riporta <indirizzo>: la rimette nel workspace di prima e la attiva
      riporta() {
        local ws
        ws=$(grep -m1 "^$1 " "$elenco" 2>/dev/null | cut -d' ' -f2 || true)
        [ -n "$ws" ] || ws=$(hyprctl activeworkspace -j | jq -r '.id')
        hyprctl dispatch "hl.dsp.window.move({ workspace = \"$ws\", window = \"address:$1\" })" >/dev/null
        hyprctl dispatch "hl.dsp.focus({ window = \"address:$1\" })" >/dev/null
        dimentica "$1"
      }

      case "$azione" in
        stato)
          # app non installata: niente icona
          if [ -n "''${6:-}" ] && ! command -v "$6" >/dev/null; then echo '{"text": ""}'; exit 0; fi
          # confronto senza distinguere maiuscole (es. Spotify si chiama "Spotify")
          attiva=$(hyprctl activewindow -j 2>/dev/null | jq -r '.class // "" | ascii_downcase')
          # finestre dell'app: visibili e ridotte
          read -r visibili ridotte < <(finestre | jq -r --arg c "$c" \
            '[.[] | select((.class | ascii_downcase) == $c)] |
             "\(map(select(.workspace.name | startswith("special:") | not)) | length) \(map(select(.workspace.name == "special:ridotte")) | length)"')
          stato="" tip="$4"
          if [ "$attiva" = "$c" ]; then
            stato="attiva"
          elif [ "$visibili" -gt 0 ]; then
            stato="aperta"
          elif [ "$ridotte" -gt 0 ]; then
            # tutte ridotte: grigia come chiusa, ma col puntino
            stato="ridotta"; tip="$5 (ridotta a icona)"
          fi
          # puntino a destra se l'app è aperta; da chiusa niente puntino e
          # niente spazio. Le icone sono alzate di 2 px (rise):
          # il font dei simboli le disegna più in basso del centro della barra
          punto='<span size="50%"> </span>•'
          [ -n "$stato" ] || punto=""
          jq -cn --arg t "<span rise=\"1536\">$3</span>$punto" --arg c "$stato" --arg tip "$tip" '{text: $t, class: ["dock", $c], tooltip: ($tip | @html)}' ;;
        apri)
          tutte=$(finestre | jq -c --arg c "$c" '[.[] | select((.class | ascii_downcase) == $c)]')
          visibile=$(jq -r 'map(select(.workspace.name | startswith("special:") | not)) | sort_by(.focusHistoryID) | .[0].address // ""' <<<"$tutte")
          ridotta=$(jq -r 'map(select(.workspace.name == "special:ridotte")) | sort_by(.focusHistoryID) | .[0].address // ""' <<<"$tutte")
          attiva=$(hyprctl activewindow -j 2>/dev/null | jq -r '.class // "" | ascii_downcase')
          # l'app è già quella attiva e ha una finestra ridotta: la riporta
          # (con due terminali, uno ridotto, il secondo clic riprende quello)
          if [ -n "$ridotta" ] && { [ -z "$visibile" ] || [ "$attiva" = "$c" ]; }; then
            riporta "$ridotta"
          elif [ -n "$visibile" ]; then
            hyprctl dispatch "hl.dsp.focus({ window = \"address:$visibile\" })" >/dev/null
          else
            # la apre Hyprland: se la barra si riavvia l'app resta aperta
            apri "$3"
          fi ;;
        riduci)
          f=$(hyprctl activewindow -j)
          a=$(jq -r '.address // ""' <<<"$f")
          [ -n "$a" ] || exit 0
          ws=$(jq -r '.workspace.id' <<<"$f")
          # da un workspace speciale (id negativo) si riporta in quello attivo
          [ "$ws" -gt 0 ] 2>/dev/null || ws=""
          dimentica "$a"
          echo "$a $ws" >> "$elenco"
          hyprctl dispatch "hl.dsp.window.move({ workspace = \"special:ridotte\", window = \"address:$a\", follow = false })" >/dev/null
          pkill -RTMIN+${toString segnale} waybar || true ;;
        ridotte|riporta)
          altre=$(finestre | jq -c --argjson dock '${classiDock}' \
            '[.[] | select(.workspace.name == "special:ridotte" and ((.class | ascii_downcase) as $k | $dock | index($k) | not))] | sort_by(.focusHistoryID)')
          if [ "$azione" = ridotte ]; then
            # nessuna: testo vuoto, l'icona sparisce
            jq -c 'if length == 0 then {text: ""} else
              {text: "󰖰 \(length)", tooltip: ("Finestre ridotte a icona\n" + (map(.title | @html) | join("\n")))} end' <<<"$altre"
          else
            a=$(jq -r '.[0].address // ""' <<<"$altre")
            [ -z "$a" ] || riporta "$a"
          fi ;;
      esac
    '';
  };

  modulo = a: lib.nameValuePair "custom/dock-${a.id}" {
    exec = "dock stato ${a.classe} '${a.simbolo}' '${a.nome}' '${a.nome}' '${a.comando}'";
    return-type = "json";
    interval = "once";
    signal = segnale;
    on-click = "dock apri ${a.classe} '${a.comando}'";
    on-click-right = "apri ${a.comando}";
  };
in
{
  home.packages = [ dock ];

  programs.waybar.settings.mainBar =
    {
      modules-center = map (a: "custom/dock-${a.id}") app;

      # finestre ridotte di app che non sono nel dock: solo quando ce ne sono
      "custom/ridotte" = {
        exec = "dock ridotte";
        return-type = "json";
        interval = "once";
        signal = segnale;
        on-click = "dock riporta";
      };
    }
    // lib.listToAttrs (map modulo app);
}
