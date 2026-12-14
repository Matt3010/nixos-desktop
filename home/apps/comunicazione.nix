{ pkgs, ... }:

# Comunicazione e musica
{
  home.packages = with pkgs; [
    discord
    telegram-desktop
    zapzap # WhatsApp
    spotify
  ];
}
