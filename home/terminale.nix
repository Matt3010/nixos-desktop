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
}
