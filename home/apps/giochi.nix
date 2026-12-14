{ pkgs, ... }:

# Giochi (Steam è nel modulo di sistema modules/giochi.nix)
{
  home.packages = with pkgs; [
    heroic # libreria Epic Games e GOG
  ];
}
