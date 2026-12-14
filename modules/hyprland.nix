{ pkgs, ... }:

{
  programs.hyprland.enable = true;

  # Il blocco schermo serve anche a livello di sistema per verificare la password
  programs.hyprlock.enable = true;

  security.polkit.enable = true;
  services.gvfs.enable = true; # chiavette USB e cestino nel file manager

  # App Electron (VS Code, Discord...) in modalità Wayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  environment.systemPackages = with pkgs; [
    git
    vim
    wget
  ];
}
