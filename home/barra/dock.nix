{ pkgs, lib, ... }:

# Dock a caratteri al centro della barra, in stile terminale.
# Ogni app è un simbolo: grigio se chiusa, chiaro se aperta, col colore
# d'accento se è la finestra attiva. Clic: apre l'app, o passa alla sua finestra se è
# già aperta; clic destro: apre sempre una finestra nuova (es. un altro terminale).
# Per aggiungere un'app, aggiungi una riga alla lista "app"
# (il simbolo si cerca su https://www.nerdfonts.com/cheat-sheet).
# Colori e spaziature: sezione "dock" in stile.css.
# Le icone si aggiornano solo quando apri, chiudi o cambi finestra:
# Hyprland avvisa la barra con il segnale 10 (hyprland/30-avvio.lua).
let
  app = [
    { id = "terminale"; classe = "kitty"; comando = "kitty"; simbolo = "󰆍"; }
    { id = "file"; classe = "org.gnome.Nautilus"; comando = "nautilus"; simbolo = "󰉋"; }
    { id = "chrome"; classe = "google-chrome"; comando = "google-chrome-stable"; simbolo = "󰊯"; }
    { id = "code"; classe = "code"; comando = "code"; simbolo = "󰨞"; }
    { id = "discord"; classe = "discord"; comando = "discord"; simbolo = "󰙯"; }
    { id = "spotify"; classe = "spotify"; comando = "spotify"; simbolo = "󰓇"; }
    { id = "steam"; classe = "steam"; comando = "steam"; simbolo = "󰓓"; }
  ];

  # segnale per la barra, mandato da hyprland/30-avvio.lua
  # (il 9 è della luce notturna)
  segnale = 10;

  dock = pkgs.writeShellApplication {
    name = "dock";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      # dock stato <classe> <simbolo> <nome>  → icona per la barra (JSON)
      # dock apri  <classe> <comando>   → apre o passa all'app
      azione="$1"; classe="''${2:-}"
      if [ "$azione" = "stato" ]; then
        # confronto senza distinguere maiuscole (es. Spotify si chiama "Spotify")
        attiva=$(hyprctl activewindow -j 2>/dev/null | jq -r '.class // "" | ascii_downcase')
        stato=""
        if [ "$attiva" = "''${classe,,}" ]; then
          stato="attiva"
        elif hyprctl clients -j 2>/dev/null | jq -e --arg c "''${classe,,}" 'any(.[]; (.class | ascii_downcase) == $c)' >/dev/null; then
          stato="aperta"
        fi
        jq -cn --arg t "$3" --arg c "$stato" --arg tip "$4" '{text: $t, class: ["dock", $c], tooltip: $tip}'
      else
        if hyprctl clients -j | jq -e --arg c "''${classe,,}" 'any(.[]; (.class | ascii_downcase) == $c)' >/dev/null; then
          hyprctl dispatch "hl.dsp.focus({ window = \"class:(?i)^($classe)\$\" })"
        else
          # la apre Hyprland: se la barra si riavvia l'app resta aperta
          apri "$3"
        fi
      fi
    '';
  };

  modulo = a: lib.nameValuePair "custom/dock-${a.id}" {
    exec = "dock stato ${a.classe} '${a.simbolo}' '${a.id} (clic destro: nuova finestra)'";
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
    { modules-center = map (a: "custom/dock-${a.id}") app; }
    // lib.listToAttrs (map modulo app);
}
