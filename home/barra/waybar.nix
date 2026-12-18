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
        tooltip-format = "Cerca app (SUPER + Spazio)";
      };

      "hyprland/workspaces" = {
        format = "{name}";
        # 8 workspace in tutto, 4 per monitor: 1-4 a sinistra, 5-8 a destra
        # (legati ai monitor in hyprland/60-regole.lua). Acceso quello del
        # monitor col mouse, più chiaro quello visibile sull'altro.
        persistent-workspaces."*" = 4;
        on-scroll-up = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'";
        on-scroll-down = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'";
      };

      "custom/ridotte" = {
        format = "󰖰";
        on-click = "hyprctl dispatch 'hl.dsp.workspace.toggle_special(\"ridotte\")'";
        tooltip-format = "Finestre ridotte";
      };

      "custom/notturna" = {
        exec = "luce-notturna stato";
        return-type = "json";
        signal = 9; # mandato da luce-notturna quando cambia
        interval = "once";
        on-click = "luce-notturna";
        tooltip-format = "Luce notturna";
      };

      tray = {
        icon-size = 16;
        spacing = 10;
      };

      pulseaudio = {
        format = "{icon}";
        format-muted = "󰖁";
        format-icons.default = [ "󰕾" ];
        tooltip-format = "Volume {volume}%";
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
        on-click = "wlogout -b 4";
        tooltip-format = "Spegni, riavvia, blocca";
      };
    };

    style = variabili + builtins.replaceStrings
      [ "@FONT@" "@ARROTONDAMENTO@" ]
      [ imp.font.mono (toString imp.aspetto.arrotondamento) ]
      (builtins.readFile ./stile.css);
  };
}
