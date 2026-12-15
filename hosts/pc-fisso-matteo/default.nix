{ config, imp, ... }:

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
      configurationLimit = 10; # versioni nel menu: la partizione di avvio non si riempie
    };
  };

  # Windows usa l'orologio in ora locale: così l'ora resta giusta in entrambi
  time.hardwareClockInLocalTime = true;

  # --- Rete ---
  networking.hostName = imp.hostname;
  networking.networkmanager.enable = true;
  # Non aspettare la rete prima del login: col cavo si collega subito dopo
  systemd.services.NetworkManager-wait-online.enable = false;

  # --- Lingua e fuso orario ---
  time.timeZone = imp.fusoOrario;
  i18n.defaultLocale = imp.lingua;
  console.keyMap = imp.tastiera;

  # --- Utente ---
  users.users.${imp.utente} = {
    isNormalUser = true;
    uid = 1000; # il primo utente creato dall'installazione; usato da modules/hdd.nix
    description = imp.nomeCompleto;
    extraGroups = [ "wheel" "networkmanager" "video" "docker" ];
  };

  # --- Nix ---
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
  };
  # una volta a settimana unisce i file doppi dello store (libera spazio
  # senza rallentare ogni rebuild)
  nix.optimise.automatic = true;

  # Pulizia settimanale: tiene le ultime 5 versioni del sistema (per tornare
  # indietro dal menu di avvio) e cancella il resto che non serve più; poi
  # rifà il menu di avvio, così non mostra versioni cancellate
  nix.gc = {
    automatic = true;
    dates = "weekly";
  };
  systemd.services.nix-gc.serviceConfig = {
    ExecStartPre = "${config.nix.package}/bin/nix-env -p /nix/var/nix/profiles/system --delete-generations +5";
    ExecStartPost = "/nix/var/nix/profiles/system/bin/switch-to-configuration boot";
  };

  nixpkgs.config.allowUnfree = true;

  # Si imposta in impostazioni.nix
  system.stateVersion = imp.stateVersion;
}
