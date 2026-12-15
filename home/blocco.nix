{ imp, ... }:

let
  c = imp.colori;
in

# Schermata di blocco: lo schermo di prima molto sfocato (non si legge
# niente), orologio grande, password.
{
  programs.hyprlock = {
    enable = true;
    settings = {
      general.hide_cursor = true;

      background = [{
        path = "screenshot"; # lo schermo al momento del blocco...
        blur_passes = 4; # ...sfocato: finestre e testi non si leggono
        blur_size = 10;
        brightness = 0.6;
      }];

      label = [
        {
          text = "$TIME";
          font_size = 96;
          font_family = imp.font.mono;
          color = "rgb(${c.testo})";
          position = "0, 160";
          halign = "center";
          valign = "center";
        }
        {
          text = "cmd[update:60000] date +'%A %d %B'";
          font_size = 20;
          font_family = imp.font.mono;
          color = "rgb(${c.testoTenue})";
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
        rounding = imp.aspetto.arrotondamento;
        outline_thickness = 1;
        outer_color = "rgb(${c.accento})";
        inner_color = "rgba(${c.sfondo}cc)";
        font_color = "rgb(${c.testo})";
        placeholder_text = "Password";
        fade_on_empty = false;
      }];
    };
  };
}
