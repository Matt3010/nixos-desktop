{ pkgs, ... }:

let
  wallpaper = "${pkgs.nixos-artwork.wallpapers.catppuccin-mocha.src}";
in
{
  # --- Hyprland ---
  programs.hyprland.enable = true;
  programs.hyprlock.enable = true;

  # --- Login grafico (ReGreet) ---
  # Schermata con sfondo, scelta utente e password; ricorda l'ultima sessione
  services.displayManager.regreet = {
    enable = true;
    theme = {
      package = pkgs.adw-gtk3;
      name = "adw-gtk3-dark";
    };
    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
    };
    font = {
      package = pkgs.nerd-fonts.jetbrains-mono;
      name = "JetBrainsMono Nerd Font";
      size = 13;
    };
    settings = {
      background = {
        path = wallpaper;
        fit = "Cover";
      };
      GTK.application_prefer_dark_theme = true;
    };
  };

  # --- Audio ---
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  # --- Bluetooth ---
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # --- Varie ---
  security.polkit.enable = true;
  services.gvfs.enable = true; # chiavette USB e cestino nel file manager

  # App Electron (VS Code, Discord...) in modalità Wayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  environment.systemPackages = with pkgs; [
    git
    vim
    wget
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    inter
    noto-fonts
    noto-fonts-color-emoji
  ];
}
