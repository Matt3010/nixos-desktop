{ pkgs, imp, ... }:

let
  c = imp.colori;
  a = imp.aspetto;
in

{
  wayland.windowManager.hyprland = {
    enable = true;
    # Usa Hyprland e il portal installati da NixOS (modules/hyprland.nix)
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
      "00-impostazioni" = ''
        imp = {
          tastiera = "${imp.tastiera}",
          font = "${imp.font.mono}",
          aspetto = {
            arrotondamento = ${toString a.arrotondamento},
            bordo = ${toString a.bordo},
            spazioTraFinestre = ${toString a.spazioTraFinestre},
            spazioDalBordo = ${toString a.spazioDalBordo},
          },
          colori = {
            sfondoScuro = "rgb(${c.sfondoScuro})",
            bordo = "rgb(${c.bordo})",
            accento = "rgb(${c.accento})",
            pulsanteChiudi = "rgb(${c.pulsanteChiudi})",
            pulsanteIngrandisci = "rgb(${c.pulsanteIngrandisci})",
            pulsanteRiduci = "rgb(${c.pulsanteRiduci})",
            sfondo = "rgb(${c.sfondo})",
          },
        }
      '';
      "10-monitor" = ./10-monitor.lua;
      "20-nvidia" = ./20-nvidia.lua;
      "30-avvio" = ./30-avvio.lua;
      "40-aspetto" = ./40-aspetto.lua;
      "50-barre-titolo" = ./50-barre-titolo.lua;
      "60-regole" = ./60-regole.lua;
      "70-scorciatoie" = ./70-scorciatoie.lua;
    };
  };
}
