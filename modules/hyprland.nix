{ pkgs, ... }:

{
  programs.hyprland.enable = true;

  # Il blocco schermo serve anche a livello di sistema per verificare la password
  programs.hyprlock.enable = true;

  services.gvfs.enable = true; # chiavette USB e cestino nel file manager

  # App Electron (VS Code, Discord...) in modalità Wayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Sintesi vocale: la accende Hyprland da solo, ma non la usa nessuno e
  # scaricherebbe quasi 1 GB di voci
  services.speechd.enable = false;

  environment.systemPackages = with pkgs; [
    git
    wget
  ];
}
