{ pkgs, ... }:

# Browser
{
  home.packages = with pkgs; [
    google-chrome
  ];
}
