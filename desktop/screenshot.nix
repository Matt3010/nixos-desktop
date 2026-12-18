{ pkgs, lib, imp, ... }:

# Screenshot con editor (Satty), col comando "screenshot":
#   screenshot            trascina per un'area, o clicca su una finestra per
#                         prenderla intera; poi si apre l'editor
#   screenshot schermo    tutto il monitor dove sei, nell'editor
#   screenshot appunti    come il primo, ma copiato subito negli appunti
# Nell'editor: frecce, testo, rettangoli, sfocatura; Invio copia negli
# appunti, CTRL + S salva nella cartella degli screenshot (impostazioni.nix,
# posti.screenshot); Esc annulla.
# Scorciatoie in hyprland/70-scorciatoie.lua (Stamp, SUPER + SHIFT + S...),
# e dalla ricerca: "Screenshot".
let
  screenshot = pkgs.writeShellApplication {
    name = "screenshot";
    runtimeInputs = with pkgs; [ grim slurp satty wl-clipboard jq ];
    text = ''
      # le finestre visibili (workspace attivi di ogni monitor) come
      # riquadri per slurp: un clic su una finestra la prende intera
      finestre() {
        hyprctl clients -j | jq -r --argjson ws "$(hyprctl monitors -j | jq '[.[].activeWorkspace.id, .[].specialWorkspace.id]')" \
          '.[] | select(.mapped and (.hidden | not)) | select(.workspace.id as $w | $ws | index($w))
               | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"'
      }
      # un solo screenshot alla volta (es. Stamp premuto due volte)
      pgrep -x slurp >/dev/null && exit 0
      case "''${1:-area}" in
        area)
          zona=$(finestre | slurp -d) || exit 0
          grim -g "$zona" -t ppm - | satty --filename - ;;
        appunti)
          zona=$(finestre | slurp -d) || exit 0
          grim -g "$zona" - | wl-copy ;;
        schermo)
          monitor=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')
          grim -o "$monitor" -t ppm - | satty --filename - ;;
        *) echo "uso: screenshot [area|schermo|appunti]" >&2; exit 1 ;;
      esac
    '';
  };

  voce = nome: comando: {
    name = nome;
    exec = comando;
    icon = "applets-screenshooter";
    terminal = false;
  };
in
{
  home.packages = [ screenshot ];

  # dalla ricerca (SUPER + Spazio → "Screenshot")
  xdg.desktopEntries = {
    screenshot-area = voce "Screenshot: area o finestra" "screenshot";
    screenshot-schermo = voce "Screenshot: schermo intero" "screenshot schermo";
  };

  xdg.configFile."satty/config.toml".text = ''
    [general]
    initial-tool = "arrow"
    copy-command = "wl-copy"
    output-filename = "${imp.posti.screenshot}/%Y-%m-%d_%H-%M-%S.png"
    early-exit = ["all"]
    corner-roundness = ${toString imp.aspetto.arrotondamento}
    actions-on-enter = ["save-to-clipboard"]
    actions-on-escape = ["exit"]
  '';

  home.activation.cartellaScreenshot = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "${imp.posti.screenshot}"
  '';
}
