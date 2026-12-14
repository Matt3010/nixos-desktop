{ pkgs, ... }:

{
  imports = [
    ./hyprland.nix
    ./waybar.nix
  ];

  home.packages = with pkgs; [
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
    settings = {
      background_opacity = "0.92";
      confirm_os_window_close = 0;
      window_padding_width = 10;
    };
  };

  # Notifiche
  services.mako.enable = true;

  # Icone di rete e Bluetooth nella barra
  services.network-manager-applet.enable = true;
  services.blueman-applet.enable = true;

  programs.git.enable = true;

  # Stesso valore di system.stateVersion
  home.stateVersion = "26.11";
}
