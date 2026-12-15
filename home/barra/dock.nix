{ pkgs, lib, ... }:

# Dock a caratteri al centro della barra, in stile terminale.
# Ogni app è un simbolo: grigio se chiusa, chiaro se aperta, azzurro se è
# la finestra attiva. Clic: apre l'app, o passa alla sua finestra se è
# già aperta. Per aggiungere un'app, aggiungi una riga alla lista "app"
# (il simbolo si cerca su https://www.nerdfonts.com/cheat-sheet).
# Colori e spaziature: sezione "dock" in stile.css.
# Le icone si aggiornano solo quando apri, chiudi o cambi finestra: "dock
# ascolta" (avviato da hyprland/30-avvio.lua) segue gli eventi di Hyprland
# e avvisa la barra con un segnale.
let
  app = [
    { id = "terminale"; classe = "kitty"; comando = "kitty"; simbolo = ""; }
    { id = "file"; classe = "org.gnome.Nautilus"; comando = "nautilus"; simbolo = ""; }
    { id = "chrome"; classe = "google-chrome"; comando = "google-chrome-stable"; simbolo = ""; }
    { id = "code"; classe = "code"; comando = "code"; simbolo = "󰨞"; }
    { id = "discord"; classe = "discord"; comando = "discord"; simbolo = "󰙯"; }
    { id = "spotify"; classe = "spotify"; comando = "spotify"; simbolo = ""; }
    { id = "steam"; classe = "steam"; comando = "steam"; simbolo = ""; }
  ];

  # segnale per la barra (il 9 è della luce notturna)
  segnale = 10;

  dock = pkgs.writeShellApplication {
    name = "dock";
    runtimeInputs = [ pkgs.jq pkgs.socat pkgs.procps ];
    text = ''
      # dock stato <classe> <simbolo>   → icona per la barra (JSON)
      # dock apri  <classe> <comando>   → apre o passa all'app
      # dock ascolta                    → aggiorna la barra a ogni evento
      azione="$1"; classe="''${2:-}"
      if [ "$azione" = "ascolta" ]; then
        socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" |
          while IFS= read -r evento; do
            case "$evento" in
              openwindow'>>'*|closewindow'>>'*|activewindow'>>'*|movewindow'>>'*)
                pkill -RTMIN+${toString segnale} waybar || true ;;
            esac
          done
      elif [ "$azione" = "stato" ]; then
        # confronto senza distinguere maiuscole (es. Spotify si chiama "Spotify")
        attiva=$(hyprctl activewindow -j 2>/dev/null | jq -r '.class // "" | ascii_downcase')
        stato=""
        if [ "$attiva" = "''${classe,,}" ]; then
          stato="attiva"
        elif hyprctl clients -j 2>/dev/null | jq -e --arg c "''${classe,,}" 'any(.[]; (.class | ascii_downcase) == $c)' >/dev/null; then
          stato="aperta"
        fi
        jq -cn --arg t "$3" --arg c "$stato" --arg tip "$classe" '{text: $t, class: ["dock", $c], tooltip: $tip}'
      else
        if hyprctl clients -j | jq -e --arg c "''${classe,,}" 'any(.[]; (.class | ascii_downcase) == $c)' >/dev/null; then
          hyprctl dispatch "hl.dsp.focus({ window = \"class:(?i)^($classe)\$\" })"
        else
          setsid -f sh -c "$3" >/dev/null 2>&1
        fi
      fi
    '';
  };

  modulo = a: lib.nameValuePair "custom/dock-${a.id}" {
    exec = "dock stato ${a.classe} '${a.simbolo}'";
    return-type = "json";
    interval = "once";
    signal = segnale;
    on-click = "dock apri ${a.classe} '${a.comando}'";
  };
in
{
  home.packages = [ dock ];

  programs.waybar.settings.mainBar =
    { modules-center = map (a: "custom/dock-${a.id}") app; }
    // lib.listToAttrs (map modulo app);
}
