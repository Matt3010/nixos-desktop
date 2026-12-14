{ pkgs, ... }:

# Utilità del desktop
{
  home.packages = with pkgs; [
    nautilus # file manager
    nwg-displays # disposizione dei monitor
    pavucontrol # volume
    btop # monitor di sistema
    wl-clipboard # appunti
  ];
}
