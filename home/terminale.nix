{ ... }:

{
  programs.kitty = {
    enable = true;
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 11;
    };
    themeFile = "Catppuccin-Mocha";
    settings = {
      background_opacity = "0.92";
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
