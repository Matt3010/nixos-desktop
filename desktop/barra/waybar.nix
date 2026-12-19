{ imp, lib, ... }:

let
  c = imp.colori;
  # tutti i colori di colori.nix come variabili CSS (@sfondo, @accento,
  # @testoTenue...), tranne quelli del terminale
  variabili = lib.concatStrings (lib.mapAttrsToList (n: v: "@define-color ${n} #${v};\n")
    (removeAttrs c [ "terminale" ]));
in

{
  # Barra unica in alto: app, workspace e statistiche (statistiche.nix) a
  # sinistra, dock al centro, icone e orologio a destra
  programs.waybar = {
    enable = true;
    systemd.enable = true; # si avvia da sola con Hyprland

    settings.mainBar = {
      layer = "top";
      position = "top";
      height = imp.aspetto.altezzaBarra;
      margin-top = imp.aspetto.spazioDalBordo;
      margin-left = imp.aspetto.spazioDalBordo;
      margin-right = imp.aspetto.spazioDalBordo;
      spacing = 0;

      modules-left = [
        "custom/launcher" "hyprland/workspaces" "custom/ridotte"
        "custom/separatore" "custom/statistiche"
      ];
      # modules-center: il dock, in dock.nix
      modules-right = [ "tray" "custom/luminosita" "custom/notturna" "pulseaudio" "clock" "custom/power" ];

      "custom/launcher" = {
        format = "󰍉";
        on-click = "vicinae toggle";
        tooltip-format = "Cerca";
      };

      "hyprland/workspaces" = {
        # puntino a destra se ci sono finestre (come nel Dock del Mac); da
        # vuoto è trasparente, così il numero non si sposta
        format = "{name}<span size=\"50%\"> </span>{icon}";
        format-icons = {
          default = "•";
          empty = "<span alpha=\"1%\">•</span>";
        };
        # 4 workspace per monitor: 1-4 a sinistra, 5-8 a destra (impostazioni.nix,
        # monitor; legati ai monitor in hyprland/60-regole.lua). Acceso quello del
        # monitor col mouse, più chiaro quello visibile sull'altro.
        persistent-workspaces."*" = imp.monitor.workspace;
        on-scroll-up = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'";
        on-scroll-down = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'";
      };

      "custom/notturna" = {
        exec = "luce-notturna stato";
        return-type = "json";
        signal = 9; # mandato da luce-notturna quando cambia
        interval = "once";
        on-click = "luce-notturna";
      };

      tray = {
        icon-size = 16;
        spacing = 10;
      };

      pulseaudio = {
        format = "{icon}";
        format-muted = "󰖁";
        format-icons.default = [ "󰕾" ];
        tooltip-format = "Volume: {volume}%";
        on-click = "apri pavucontrol";
        on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      };

      clock = {
        format = "{:L%a %d %b  %H:%M}"; # L: giorni e mesi in italiano
        tooltip-format = "<tt>{calendar}</tt>";
        locale = imp.lingua;
      };

      "custom/power" = {
        format = "⏻";
        # 4 pulsanti piccoli al centro (margini in pixel)
        on-click = "wlogout -b 4 -T 450 -B 450 -L 560 -R 560";
        tooltip-format = "Alimentazione";
      };
    };

    style = variabili + builtins.replaceStrings
      [ "@FONT@" "@ARROTONDAMENTO@" ]
      [ imp.font.mono (toString imp.aspetto.arrotondamento) ]
      (builtins.readFile ./stile.css);
  };
}
