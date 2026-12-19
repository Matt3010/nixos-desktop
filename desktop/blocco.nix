{ config, pkgs, imp, ... }:

let
  c = imp.colori;
  sfondo = "${config.home.profileDirectory}/bin/sfondo";

  # blocca: blocca lo schermo (SUPER + L, menu ⏻, inattività, sospensione).
  # Non passa da "loginctl lock-session", che logind rifiuta se la sessione
  # è partita come quella del login (desktop/login.nix). Lo sfondo si ferma
  # finché lo schermo è bloccato.
  # blocca --accesso (all'avvio, hyprland/30-avvio.lua): se hyprlock non
  # parte, chiude la sessione invece di lasciare il desktop aperto.
  blocca = pkgs.writeShellScriptBin "blocca" ''
    pidof hyprlock >/dev/null && exit 0
    hyprlock & blocco=$!
    ${sfondo} pausa
    esito=0; wait "$blocco" || esito=$?
    if [ "$esito" -ne 0 ] && [ "''${1:-}" = --accesso ]; then
      hyprctl dispatch 'hl.dsp.exit()'
    fi
    ${sfondo} riprendi
  '';
in

# Schermata di blocco: lo schermo di prima molto sfocato (non si legge
# niente), orologio grande, password.
{
  home.packages = [ blocca ];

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
