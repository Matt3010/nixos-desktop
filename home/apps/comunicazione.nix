{ pkgs, ... }:

# Comunicazione
{
  home.packages = with pkgs; [
    discord
    telegram-desktop
    zapzap # WhatsApp
  ];
}
