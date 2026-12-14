{ ... }:

{
  # Barra in alto, trasparente: due "pillole" ai lati, il dock al centro
  programs.waybar = {
    enable = true;
    systemd.enable = true; # si avvia da sola con Hyprland

    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 44;
      margin-top = 8;
      margin-left = 12;
      margin-right = 12;
      spacing = 4;

      modules-left = [ "custom/launcher" "hyprland/workspaces" "custom/ridotte" ];
      modules-center = [ ]; # qui sopra si appoggia il dock
      modules-right = [ "tray" "custom/tema" "pulseaudio" "clock" "custom/power" ];

      "custom/launcher" = {
        format = "";
        on-click = "nwg-drawer";
        tooltip-format = "Applicazioni";
      };

      "hyprland/workspaces" = {
        format = "{icon}";
        format-icons = {
          active = "●";
          default = "○";
          empty = "○";
        };
        persistent-workspaces."*" = 4;
        on-scroll-up = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'";
        on-scroll-down = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'";
      };

      "custom/ridotte" = {
        format = "󰖰";
        on-click = "hyprctl dispatch 'hl.dsp.workspace.toggle_special(\"ridotte\")'";
        tooltip-format = "Finestre ridotte";
      };

      "custom/tema" = {
        exec = "tema-chiaro-scuro stato";
        signal = 8;
        interval = "once";
        on-click = "tema-chiaro-scuro";
        tooltip-format = "Tema chiaro / scuro";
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
        on-click = "pavucontrol";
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

    style = ./stile.css;
  };
}
