{ pkgs, lib, ... }:

# Dock a caratteri al centro della barra, in stile terminale.
# Ogni app è un simbolo: grigio se chiusa, chiaro se aperta, giallo (come il
# pallino riduci) se tutte le sue finestre sono ridotte,
# col colore d'accento se è la finestra attiva.
# Clic: apre l'app; se è aperta passa alla sua finestra; se è ridotta la
# riporta dov'era, come su Windows. Clic destro: apre sempre una finestra
# nuova (es. un altro terminale).
# Riduci (pallino giallo nella barra del titolo): la finestra si nasconde.
# Le finestre ridotte di app che non sono nel dock si vedono a sinistra
# nella barra (󰖰 e il numero), solo quando ce ne sono: clic per riportarle.
# Per aggiungere un'app, aggiungi una riga alla lista "app"
# (il simbolo si cerca su https://www.nerdfonts.com/cheat-sheet).
# Colori e spaziature: sezione "dock" in stile.css.
# Le icone si aggiornano solo quando apri, chiudi o cambi finestra:
# Hyprland avvisa la barra con il segnale 10 (hyprland/30-avvio.lua).
let
  app = [
    { id = "terminale"; nome = "Terminale"; classe = "kitty"; comando = "kitty"; simbolo = "󰆍"; }
    { id = "file"; nome = "File"; classe = "org.gnome.Nautilus"; comando = "nautilus"; simbolo = "󰉋"; }
    { id = "chrome"; nome = "Google Chrome"; classe = "google-chrome"; comando = "google-chrome-stable"; simbolo = "󰊯"; }
    { id = "code"; nome = "Visual Studio Code"; classe = "code"; comando = "code"; simbolo = "󰨞"; }
    { id = "discord"; nome = "Discord"; classe = "discord"; comando = "discord"; simbolo = "󰙯"; }
    { id = "spotify"; nome = "Spotify"; classe = "spotify"; comando = "spotify"; simbolo = "󰓇"; }
    { id = "steam"; nome = "Steam"; classe = "steam"; comando = "steam"; simbolo = "󰓓"; }
  ];

  # segnale per la barra, mandato da hyprland/30-avvio.lua
  # (il 9 è della luce notturna)
  segnale = 10;

  # le classi del dock, in minuscolo, per riconoscere le altre app
  classiDock = builtins.toJSON (map (a: lib.toLower a.classe) app);

  dock = pkgs.writeShellApplication {
    name = "dock";
    runtimeInputs = with pkgs; [ jq coreutils gnugrep ];
    text = ''
      # dock stato <classe> <simbolo> <tooltip> <nome>  → icona (JSON)
      # dock apri  <classe> <comando>         → apre, passa o riporta l'app
      # dock riduci                           → nasconde la finestra attiva
      # dock ridotte                          → icona delle altre ridotte (JSON)
      # dock riporta                          → riporta l'ultima delle altre
      run="''${XDG_RUNTIME_DIR:-/tmp}"
      # dove erano le finestre ridotte: "indirizzo workspace" per riga
      elenco="$run/ridotte"
      azione="$1"; classe="''${2:-}"; c="''${classe,,}"
      finestre() { hyprctl clients -j 2>/dev/null; }

      # riporta <indirizzo>: la rimette nel workspace di prima e la attiva
      riporta() {
        local ws
        ws=$(grep -m1 "^$1 " "$elenco" 2>/dev/null | cut -d' ' -f2 || true)
        [ -n "$ws" ] || ws=$(hyprctl activeworkspace -j | jq -r '.id')
        hyprctl dispatch "hl.dsp.window.move({ workspace = \"$ws\", window = \"address:$1\" })" >/dev/null
        hyprctl dispatch "hl.dsp.focus({ window = \"address:$1\" })" >/dev/null
        grep -v "^$1 " "$elenco" > "$elenco.nuovo" 2>/dev/null || true
        mv -f "$elenco.nuovo" "$elenco"
      }

      case "$azione" in
        stato)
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
            # tutte ridotte: del colore del pallino riduci
            stato="ridotta"; tip="$5 (ridotta a icona)"
          fi
          jq -cn --arg t "$3" --arg c "$stato" --arg tip "$tip" '{text: $t, class: ["dock", $c], tooltip: $tip}' ;;
        apri)
          tutte=$(finestre | jq -c --arg c "$c" '[.[] | select((.class | ascii_downcase) == $c)]')
          visibile=$(jq -r 'map(select(.workspace.name | startswith("special:") | not)) | sort_by(.focusHistoryID) | .[0].address // ""' <<<"$tutte")
          ridotta=$(jq -r 'map(select(.workspace.name == "special:ridotte")) | sort_by(.focusHistoryID) | .[0].address // ""' <<<"$tutte")
          if [ -n "$visibile" ]; then
            hyprctl dispatch "hl.dsp.focus({ window = \"address:$visibile\" })" >/dev/null
          elif [ -n "$ridotta" ]; then
            riporta "$ridotta"
          else
            # la apre Hyprland: se la barra si riavvia l'app resta aperta
            apri "$3"
          fi ;;
        riduci)
          f=$(hyprctl activewindow -j)
          a=$(jq -r '.address // ""' <<<"$f")
          [ -n "$a" ] || exit 0
          echo "$a $(jq -r '.workspace.id' <<<"$f")" >> "$elenco"
          hyprctl dispatch "hl.dsp.window.move({ workspace = \"special:ridotte\", window = \"address:$a\", follow = false })" >/dev/null
          pkill -RTMIN+${toString segnale} waybar || true ;;
        ridotte|riporta)
          altre=$(finestre | jq -c --argjson dock '${classiDock}' \
            '[.[] | select(.workspace.name == "special:ridotte" and ((.class | ascii_downcase) as $k | $dock | index($k) | not))] | sort_by(.focusHistoryID)')
          if [ "$azione" = ridotte ]; then
            # nessuna: testo vuoto, l'icona sparisce
            jq -c 'if length == 0 then {text: ""} else
              {text: "󰖰 \(length)", tooltip: ("Finestre ridotte a icona\n" + (map(.title) | join("\n")))} end' <<<"$altre"
          else
            a=$(jq -r '.[0].address // ""' <<<"$altre")
            [ -z "$a" ] || riporta "$a"
          fi ;;
      esac
    '';
  };

  modulo = a: lib.nameValuePair "custom/dock-${a.id}" {
    exec = "dock stato ${a.classe} '${a.simbolo}' '${a.nome}' '${a.nome}'";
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
