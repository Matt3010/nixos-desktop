{ pkgs, imp, ... }:

{
  fonts.packages = with pkgs; [
    nerd-fonts.${imp.font.pacchettoMono} # terminale
    nerd-fonts.symbols-only # icone della barra: tutte della stessa grandezza
    inter # interfaccia
    noto-fonts
    noto-fonts-color-emoji
  ];

  # Font per siti e app che non ne indicano uno (quello dell'interfaccia è
  # in desktop/tema.nix)
  fonts.fontconfig.defaultFonts = {
    sansSerif = [ imp.font.testo "Noto Sans" ];
    serif = [ "Noto Serif" ];
    monospace = [ imp.font.mono ];
    emoji = [ "Noto Color Emoji" ];
  };
}
