{ pkgs, lib, imp, ... }:

let
  # apri <comando>: il programma lo fa partire Hyprland, così resta aperto
  # anche se si riavvia chi l'ha lanciato (barra, notifiche...)
  apri = pkgs.writeShellScriptBin "apri" ''
    exec hyprctl dispatch "hl.dsp.exec_cmd(\"$*\")" >/dev/null
  '';
in

{
  home.packages = [ apri pkgs.playerctl pkgs.hyprpicker ];

  wayland.windowManager.hyprland = {
    enable = true;
    # Usa Hyprland e il portal installati da NixOS (desktop/hyprland/sistema.nix)
    package = null;
    portalPackage = null;

    # Da Hyprland 0.57 la configurazione si scrive in Lua
    configType = "lua";

    # Barre del titolo con i pulsanti (configurate in 50-barre-titolo.lua)
    plugins = [ pkgs.hyprlandPlugins.hyprbars ];

    # Un file Lua per sezione, caricati in ordine di numero
    # (finiscono in ~/.config/hypr/ accanto a hyprland.lua)
    extraLuaFiles = {
      # Valori da impostazioni.nix e colori.nix, usati dagli altri file
      # come imp.colori.accento, imp.aspetto.bordo, ecc.
      # (tutti i colori della palette, tranne quelli del terminale)
      "00-impostazioni" = "imp = " + lib.generators.toLua { } {
        inherit (imp) tastiera aspetto monitor;
        font = imp.font.mono;
        dimensioneFont = imp.font.dimensione;
        colori = lib.mapAttrs (_: v: "rgb(${v})") (removeAttrs imp.colori [ "terminale" ]);
      };
      "10-monitor" = ./10-monitor.lua;
      "30-avvio" = ./30-avvio.lua;
      "40-aspetto" = ./40-aspetto.lua;
      "50-barre-titolo" = ./50-barre-titolo.lua;
      "60-regole" = ./60-regole.lua;
      "70-scorciatoie" = ./70-scorciatoie.lua;
    };
  };
}
