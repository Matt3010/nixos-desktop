{ config, pkgs, lib, imp, ... }:

# Login grafico (ReGreet): scelta utente e password, ricorda l'ultima
# sessione. Gira dentro un piccolo Hyprland solo per il login, così sotto
# il riquadro di accesso c'è lo stesso sfondo animato a puntini del desktop
# (home/sfondo, con il tema e lo stile di impostazioni.nix).
let
  hyprland = config.programs.hyprland.package;
  sfondo = import ../home/sfondo/comando.nix { inherit pkgs imp; };
  shader = pkgs.runCommand "sfondo-login.frag" { } ''
    ${sfondo}/bin/sfondo shader ${imp.sfondo.tema} ${imp.sfondo.stile} > $out
  '';

  # sfondo su ogni monitor, poi ReGreet; dopo l'accesso Hyprland si chiude
  # e greetd avvia la sessione
  avvio = pkgs.writeShellScript "login-avvio" ''
    for monitor in $(${hyprland}/bin/hyprctl monitors -j | ${pkgs.jq}/bin/jq -r '.[].name'); do
      ${pkgs.glpaper}/bin/glpaper -f ${toString imp.sfondo.fps} "$monitor" ${shader} &
    done
    ${lib.getExe config.services.displayManager.regreet.package}
    ${hyprland}/bin/hyprctl dispatch 'hl.dsp.exit()'
  '';

  configurazione = pkgs.writeText "login-hyprland.lua" ''
    hl.monitor({ output = "", mode = "highrr", position = "auto", scale = 1 })
    hl.config({
      misc = { disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0 },
      ecosystem = { no_update_news = true, no_donation_nag = true },
      cursor = { no_hardware_cursors = true },
    })
    -- il riquadro di accesso al centro, senza bordi; attorno si vede lo sfondo
    hl.window_rule({
      name = "riquadro-login",
      match = { class = ".*" },
      float = true,
      center = true,
      size = "560 480",
      border_size = 0,
      no_shadow = true,
      rounding = ${toString imp.aspetto.arrotondamento},
    })
    hl.on("hyprland.start", function()
      hl.exec_cmd("${avvio}")
    end)
  '';
in
{
  services.greetd.settings.default_session.command =
    "${pkgs.dbus}/bin/dbus-run-session ${hyprland}/bin/Hyprland --config ${configurazione}";

  services.displayManager.regreet = {
    enable = true;
    theme = {
      package = pkgs.adw-gtk3;
      name = "adw-gtk3-dark";
    };
    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
    };
    font = {
      package = pkgs.nerd-fonts.${imp.font.pacchettoMono};
      name = imp.font.mono;
      size = 13;
    };
    # Stesso arrotondamento del resto del desktop; il fondo della finestra
    # quasi opaco, così il riquadro si stacca dallo sfondo a puntini
    extraCss = ''
      * { border-radius: ${toString imp.aspetto.arrotondamento}px; }
      window { background-color: alpha(#${imp.colori.sfondo}, 0.92); }
    '';
    settings.GTK.application_prefer_dark_theme = true;
  };
}
