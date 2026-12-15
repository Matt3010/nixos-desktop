{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules
  ];

  # --- Boot: GRUB con menu per scegliere tra NixOS e Windows ---
  boot.loader = {
    efi.canTouchEfiVariables = true;
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      useOSProber = true; # trova Windows da solo
    };
  };

  # Windows usa l'orologio in ora locale: così l'ora resta giusta in entrambi
  time.hardwareClockInLocalTime = true;

  # --- Rete ---
  networking.hostName = "pc-fisso-matteo";
  networking.networkmanager.enable = true;
  # Non aspettare la rete prima del login: col cavo si collega subito dopo
  systemd.services.NetworkManager-wait-online.enable = false;

  # --- Lingua e fuso orario ---
  time.timeZone = "Europe/Rome";
  i18n.defaultLocale = "it_IT.UTF-8";
  console.keyMap = "us";

  # --- Utente ---
  users.users.matteo = {
    isNormalUser = true;
    description = "Matteo";
    extraGroups = [ "wheel" "networkmanager" "video" "docker" ];
  };

  # --- Nix ---
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nixpkgs.config.allowUnfree = true;

  # NON cambiarlo: lascia il valore che NixOS ha scritto in /etc/nixos/configuration.nix
  system.stateVersion = "26.11";
}
