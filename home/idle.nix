{ pkgs, ... }:

let
  wallpaper = "${pkgs.nixos-artwork.wallpapers.catppuccin-mocha.src}";
in
{
  # --- Salvaschermo ---
  # 10 min senza usare il PC: blocco · 15 min: monitor spenti
  # (non scatta mentre guardi un video o giochi a schermo intero)
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
      };
      listener = [
        {
          timeout = 600;
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = 900;
          on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
          on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
        }
      ];
    };
  };

  # --- Schermata di blocco: sfondo sfocato, orologio grande, password ---
  programs.hyprlock = {
    enable = true;
    settings = {
      general.hide_cursor = true;

      background = [{
        path = wallpaper;
        blur_passes = 3;
        blur_size = 8;
        brightness = 0.6;
      }];

      label = [
        {
          text = "$TIME";
          font_size = 96;
          font_family = "Inter";
          color = "rgba(205, 214, 244, 1.0)";
          position = "0, 160";
          halign = "center";
          valign = "center";
        }
        {
          text = "cmd[update:60000] date +'%A %d %B'";
          font_size = 20;
          font_family = "Inter";
          color = "rgba(166, 173, 200, 1.0)";
          position = "0, 70";
          halign = "center";
          valign = "center";
        }
      ];

      input-field = [{
        size = "280, 50";
        position = "0, -60";
        halign = "center";
        valign = "center";
        rounding = 14;
        outline_thickness = 2;
        outer_color = "rgba(137, 180, 250, 0.6)";
        inner_color = "rgba(30, 30, 46, 0.8)";
        font_color = "rgba(205, 214, 244, 1.0)";
        placeholder_text = "Password";
        fade_on_empty = false;
      }];
    };
  };
}
