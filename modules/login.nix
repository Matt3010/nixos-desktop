{ config, pkgs, lib, imp, ... }:

# Login grafico (ReGreet): scelta utente e password, ricorda l'ultima
# sessione. Gira dentro un piccolo Hyprland solo per il login, così sotto
# il riquadro di accesso c'è lo stesso sfondo animato a puntini del desktop
# (home/sfondo, con il tema e lo stile di impostazioni.nix).
let
  hyprland = config.programs.hyprland.package;
  hm = config.home-manager.users.${imp.utente};
  sfondo = import ../home/sfondo/comando.nix { inherit pkgs imp; };
  # sfondo su ogni monitor, poi ReGreet; dopo l'accesso Hyprland si chiude
  # e greetd avvia la sessione. Come sul desktop ogni monitor disegna il
  # suo pezzo di un unico sfondo (sfondo monitori), che combacia al bordo.
  avvio = pkgs.writeShellScript "login-avvio" ''
    export PATH=${hyprland}/bin:$PATH HOME="''${HOME:-/var/empty}"
    dir=$(mktemp -d)
    ${sfondo}/bin/sfondo monitori | while read -r monitor posto; do
      ${sfondo}/bin/sfondo shader ${imp.sfondo.tema} ${imp.sfondo.stile} "$posto" > "$dir/$monitor.frag"
      ${pkgs.glpaper}/bin/glpaper -f ${toString imp.sfondo.fps} "$monitor" "$dir/$monitor.frag" &
    done
    ${lib.getExe config.services.displayManager.regreet.package}
    ${hyprland}/bin/hyprctl dispatch 'hl.dsp.exit()'
  '';

  configurazione = pkgs.writeText "login-hyprland.lua" ''
    hl.monitor({ output = "", mode = "highres", position = "auto", scale = 1 })
    hl.config({
      -- disable_watchdog_warning: niente avviso "senza start-hyprland"
      misc = {
        disable_hyprland_logo = true, disable_splash_rendering = true,
        force_default_wallpaper = 0, disable_watchdog_warning = true,
      },
      decoration = { blur = { enabled = false } },
      ecosystem = { no_update_news = true, no_donation_nag = true },
    })
    hl.on("hyprland.start", function()
      hl.exec_cmd("${avvio}")
    end)
  '';
in
{
  services.greetd.settings.default_session.command =
    "${pkgs.dbus}/bin/dbus-run-session ${hyprland}/bin/Hyprland --config ${configurazione}";

  # Tema, icone, cursore e font gli stessi del desktop (home/tema.nix)
  services.displayManager.regreet = {
    enable = true;
    theme = { inherit (hm.gtk.theme) package name; };
    iconTheme = { inherit (hm.gtk.iconTheme) package name; };
    cursorTheme = { inherit (hm.home.pointerCursor) package name; };
    font = {
      inherit (hm.gtk.font) package name;
      size = 13;
    };
    # ReGreet occupa tutto lo schermo: la finestra è trasparente, così
    # attorno al riquadro di accesso si vede lo sfondo a puntini
    extraCss = ''
      * { border-radius: ${toString imp.aspetto.arrotondamento}px; }
      window { background-color: transparent; }
    '';
    settings.GTK.application_prefer_dark_theme = true;
  };
}
