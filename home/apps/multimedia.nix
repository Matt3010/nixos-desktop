{ pkgs, ... }:

# Musica e video
{
  home.packages = with pkgs; [
    spotify
    vlc
  ];
}
