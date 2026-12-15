{ ... }:

# Schermata di blocco: schermo sfocato, orologio grande, password
{
  programs.hyprlock = {
    enable = true;
    settings = {
      general.hide_cursor = true;

      background = [{
        path = "screenshot"; # lo schermo attuale, sfocato: segue lo sfondo scelto
        blur_passes = 3;
        blur_size = 8;
        brightness = 0.6;
      }];

      label = [
        {
          text = "$TIME";
          font_size = 96;
          font_family = "JetBrainsMono Nerd Font";
          color = "rgba(205, 214, 244, 1.0)";
          position = "0, 160";
          halign = "center";
          valign = "center";
        }
        {
          text = "cmd[update:60000] date +'%A %d %B'";
          font_size = 20;
          font_family = "JetBrainsMono Nerd Font";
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
        rounding = 6;
        outline_thickness = 1;
        outer_color = "rgba(137, 180, 250, 1.0)";
        inner_color = "rgba(30, 30, 46, 0.8)";
        font_color = "rgba(205, 214, 244, 1.0)";
        placeholder_text = "Password";
        fade_on_empty = false;
      }];
    };
  };
}
