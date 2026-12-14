{ pkgs, ... }:

{
  imports = [
    ./hyprland.nix
    ./waybar.nix
    ./theme.nix
    ./idle.nix
  ];

  home.packages = with pkgs; [
    # Browser
    google-chrome

    # Sviluppo
    vscode
    phpstorm
    webstorm
    sublime-merge # client Git, il più simile a Fork (che non esiste per Linux)

    # Comunicazione e musica
    discord
    telegram-desktop
    zapzap # WhatsApp
    spotify

    # Giochi
    heroic # libreria Epic Games (e GOG)

    # Desktop gestibile col mouse
    nwg-dock-hyprland # dock in alto
    nwg-drawer # griglia delle app
    nwg-displays # disposizione dei monitor
    nwg-look # temi, icone e cursore
    swaybg # sfondo
    nautilus # file manager
    pavucontrol # volume
    btop # monitor di sistema
    grim
    slurp
    wl-clipboard
  ];

  # Terminale
  programs.kitty = {
    enable = true;
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 11;
    };
    themeFile = "Catppuccin-Mocha";
    settings = {
      background_opacity = "0.92";
      confirm_os_window_close = 0;
      window_padding_width = 10;
    };
  };

  # Notifiche in alto a destra, stesso stile della barra
  services.mako = {
    enable = true;
    settings = {
      font = "Inter 11";
      background-color = "#1e1e2ef0";
      text-color = "#cdd6f4";
      border-color = "#89b4fa40";
      border-size = 1;
      border-radius = 14;
      padding = "12";
      margin = "12";
      default-timeout = 5000;
    };
  };

  # Icone di rete e Bluetooth nella barra
  services.network-manager-applet.enable = true;
  services.blueman-applet.enable = true;

  programs.git.enable = true;

  # Stesso valore di system.stateVersion
  home.stateVersion = "26.11";
}
