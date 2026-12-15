{ imp, lib, ... }:

let
  c = imp.colori;
  # colori di colori.nix come variabili CSS (@sfondo, @accento, ...)
  variabili = lib.concatStrings (lib.mapAttrsToList (n: v: "@define-color ${n} #${v};\n") {
    sfondo = c.sfondo;
    superficie = c.superficie;
    bordo = c.bordo;
    testo = c.testo;
    testo_tenue = c.testoTenue;
    spento = c.spento;
    accento = c.accento;
    rosso = c.rosso;
    giallo = c.giallo;
  });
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
        "custom/separatore" "cpu" "memory" "temperature" "custom/temp-gpu" "disk"
      ];
      # modules-center: il dock, in dock.nix
      modules-right = [ "tray" "custom/notturna" "pulseaudio" "clock" "custom/power" ];

      "custom/launcher" = {
        format = "";
        on-click = "vicinae toggle";
        tooltip-format = "Cerca app (SUPER + Spazio)";
      };

      "hyprland/workspaces" = {
        format = "{name}";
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
        signal = 9;
        interval = 30;
        on-click = "luce-notturna";
        tooltip-format = "Luce notturna";
      };

      tray = {
        icon-size = 16;
        spacing = 10;
      };

      pulseaudio = {
        format = "{icon}";
        format-muted = "󰝟";
        format-icons.default = [ "󰕿" "󰖀" "󰕾" ];
        tooltip-format = "Volume {volume}%";
        on-click = "hyprctl dispatch 'hl.dsp.exec_cmd(\"pavucontrol\")'";
        on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      };

      clock = {
        format = "{:%a %d %b  %H:%M}";
        tooltip-format = "<tt>{calendar}</tt>";
        locale = "it_IT.UTF-8";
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
