{ pkgs, imp, ... }:

{
  fonts.packages = with pkgs; [
    nerd-fonts.${imp.font.pacchettoMono} # terminale
    nerd-fonts.symbols-only # icone della barra: tutte della stessa grandezza
    inter # interfaccia
    noto-fonts
    noto-fonts-color-emoji
  ];

  # Font usati dai siti e dalle app che non ne indicano uno:
  # testo normale in Inter, codice in JetBrains Mono.
  # (Il monospace dell'interfaccia è in desktop/tema.nix; i siti che hanno
  # un font proprio continuano a usare quello.)
  fonts.fontconfig.defaultFonts = {
    sansSerif = [ imp.font.testo "Noto Sans" ];
    serif = [ "Noto Serif" ];
    monospace = [ imp.font.mono ];
    emoji = [ "Noto Color Emoji" ];
  };
}
