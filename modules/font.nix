{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono # terminale e icone della barra
    inter # interfaccia
    noto-fonts
    noto-fonts-color-emoji
  ];
}
