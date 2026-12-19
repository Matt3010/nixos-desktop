{ pkgs, ... }:

# Screenshot di una sezione, copiato negli appunti: trascina per scegliere
# l'area, o clicca su una finestra per prenderla intera; poi incolla dove
# ti serve. Esc annulla.
# Scorciatoia: ALT + SHIFT + 2 (hyprland/70-scorciatoie.lua).
let
  screenshot = pkgs.writeShellApplication {
    name = "screenshot";
    runtimeInputs = with pkgs; [ grim slurp wl-clipboard jq ];
    text = ''
      # le finestre visibili (workspace attivi di ogni monitor) come
      # riquadri per slurp: un clic su una finestra la prende intera
      finestre() {
        hyprctl clients -j | jq -r --argjson ws "$(hyprctl monitors -j | jq '[.[].activeWorkspace.id, .[].specialWorkspace.id]')" \
          '.[] | select(.mapped and (.hidden | not)) | select(.workspace.id as $w | $ws | index($w))
               | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"'
      }
      # un solo screenshot alla volta (es. scorciatoia premuta due volte)
      pgrep -x slurp >/dev/null && exit 0
      zona=$(finestre | slurp -d) || exit 0
      grim -g "$zona" - | wl-copy
    '';
  };
in
{
  home.packages = [ screenshot ];
}
