{ pkgs, ... }:

# Comunicazione
{
  home.packages = with pkgs; [
    discord
    zapzap # WhatsApp
  ];
}
