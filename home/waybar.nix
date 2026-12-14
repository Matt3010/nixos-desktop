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
      modules-right = [ "tray" "pulseaudio" "clock" "custom/power" ];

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

    style = ''
      * {
        font-family: "Inter", "JetBrainsMono Nerd Font";
        font-size: 13px;
        border: none;
        border-radius: 0;
        min-height: 0;
      }

      window#waybar {
        background: transparent;
        color: #cdd6f4;
      }

      .modules-left,
      .modules-right {
        background: rgba(30, 30, 46, 0.85);
        border: 1px solid rgba(137, 180, 250, 0.15);
        border-radius: 16px;
        padding: 0 8px;
      }

      #custom-launcher {
        color: #89b4fa;
        font-size: 18px;
        padding: 0 12px 0 6px;
      }

      #workspaces button {
        color: #6c7086;
        background: transparent;
        padding: 0 5px;
      }
      #workspaces button.active { color: #89b4fa; }
      #workspaces button:hover {
        background: rgba(205, 214, 244, 0.1);
        border-radius: 10px;
      }

      #custom-ridotte,
      #tray,
      #pulseaudio,
      #clock {
        padding: 0 10px;
      }
      #pulseaudio { font-size: 16px; }

      #custom-power {
        color: #f38ba8;
        font-size: 15px;
        padding: 0 8px 0 10px;
      }

      tooltip {
        background: rgba(30, 30, 46, 0.95);
        border: 1px solid rgba(137, 180, 250, 0.2);
        border-radius: 10px;
      }
    '';
  };

  # Menu di spegnimento a tutto schermo
  programs.wlogout = {
    enable = true;
    layout = [
      { label = "lock"; action = "loginctl lock-session"; text = "Blocca"; keybind = "l"; }
      { label = "logout"; action = "hyprctl dispatch 'hl.dsp.exit()'"; text = "Esci"; keybind = "e"; }
      { label = "reboot"; action = "systemctl reboot"; text = "Riavvia"; keybind = "r"; }
      { label = "shutdown"; action = "systemctl poweroff"; text = "Spegni"; keybind = "s"; }
    ];
  };
}
