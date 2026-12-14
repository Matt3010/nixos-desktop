{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono # terminale e icone della barra
    inter # interfaccia
    noto-fonts
    noto-fonts-color-emoji
  ];

  # Font usati dai siti e dalle app che non ne indicano uno:
  # testo normale in Inter, codice in JetBrains Mono.
  # (Il monospace dell'interfaccia è in home/tema.nix; i siti che hanno
  # un font proprio continuano a usare quello.)
  fonts.fontconfig.defaultFonts = {
    sansSerif = [ "Inter" "Noto Sans" ];
    serif = [ "Noto Serif" ];
    monospace = [ "JetBrainsMono Nerd Font" ];
    emoji = [ "Noto Color Emoji" ];
  };
}
