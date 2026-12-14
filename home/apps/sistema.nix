{ pkgs, ... }:

# Utilità del desktop
{
  home.packages = with pkgs; [
    nautilus # file manager
    nwg-drawer # griglia delle app
    nwg-displays # disposizione dei monitor
    pavucontrol # volume
    btop # monitor di sistema
    wl-clipboard # appunti
  ];
}
