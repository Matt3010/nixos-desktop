{ pkgs, ... }:

# Screenshot di una sezione, copiato negli appunti: trascina per scegliere
# l'area, poi incolla dove ti serve. Esc annulla.
# Scorciatoia: ALT + SHIFT + 2 (hyprland/70-scorciatoie.lua).
let
  screenshot = pkgs.writeShellApplication {
    name = "screenshot";
    runtimeInputs = with pkgs; [ grim slurp wl-clipboard procps ];
    text = ''
      # un solo screenshot alla volta (es. scorciatoia premuta due volte)
      pgrep -x slurp >/dev/null && exit 0
      zona=$(slurp -d) || exit 0
      grim -g "$zona" - | wl-copy
    '';
  };
in
{
  home.packages = [ screenshot ];
}
