{ pkgs, ... }:

# Utilità del desktop
{
  home.packages = with pkgs; [
    nautilus # file manager
    nwg-drawer # griglia delle app
    nwg-displays # disposizione dei monitor
    nwg-look # temi, icone e cursore
    pavucontrol # volume
    btop # monitor di sistema
    grim # screenshot
    slurp # selezione dell'area
    wl-clipboard # appunti
  ];
}
