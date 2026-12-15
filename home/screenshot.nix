{ pkgs, lib, imp, ... }:

# Screenshot con editor (Satty)
#   Stamp          → selezioni un'area e si apre l'editor: frecce, testo,
#                    rettangoli, sfocatura; Invio copia negli appunti,
#                    CTRL + S salva in ~/Immagini/Screenshot
#   SHIFT + Stamp  → area copiata subito negli appunti, senza editor
# (scorciatoie in hyprland/70-scorciatoie.lua)
{
  home.packages = with pkgs; [
    satty
    grim # cattura
    slurp # selezione dell'area
  ];

  xdg.configFile."satty/config.toml".text = ''
    [general]
    initial-tool = "arrow"
    copy-command = "wl-copy"
    output-filename = "~/Immagini/Screenshot/%Y-%m-%d_%H-%M-%S.png"
    early-exit = ["all"]
    corner-roundness = ${toString imp.aspetto.arrotondamento}
    actions-on-enter = ["save-to-clipboard"]
    actions-on-escape = ["exit"]
  '';

  home.activation.cartellaScreenshot = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/Immagini/Screenshot"
  '';
}
