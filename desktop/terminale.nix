{ imp, lib, ... }:

let
  c = imp.colori;
in

{
  programs.kitty = {
    enable = true;
    font = {
      name = imp.font.mono;
      size = imp.font.dimensioneTerminale;
    };
    # colori da colori.nix
    settings = {
      background = "#${c.sfondo}";
      foreground = "#${c.testo}";
      cursor = "#${c.accento}";
      selection_background = "#${c.bordo}";
      selection_foreground = "#${c.testo}";
      url_color = "#${c.accento}";
    } // lib.listToAttrs (lib.imap0 (i: v: lib.nameValuePair "color${toString i}" "#${v}") c.terminale) // {
      confirm_os_window_close = 0;
      window_padding_width = 10;
    };
  };

  # Prompt con cartella, branch Git e versione di Node
  programs.starship = {
    enable = true;
    enableBashIntegration = true;
    settings = {
      add_newline = false;
      character = {
        success_symbol = "[❯](bold blue)";
        error_symbol = "[❯](bold red)";
      };
    };
  };

  # CTRL + R: cerca tra i comandi già usati · CTRL + T: cerca un file
  programs.fzf = {
    enable = true;
    enableBashIntegration = true;
  };

  # "z nome" salta alla cartella più usata che contiene "nome"
  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
  };
}
