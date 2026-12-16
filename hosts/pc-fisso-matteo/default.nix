{ config, pkgs, imp, ... }:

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
      # GRUB anche come avvio "di riserva" (quello che il PC usa se il BIOS
      # perde le voci di avvio, es. dopo un aggiornamento del BIOS), al
      # posto del systemd-boot lasciato dall'installatore, e via i suoi avanzi
      extraInstallCommands = let
        efi = config.boot.loader.efi.efiSysMountPoint;
        cu = "${pkgs.coreutils}/bin";
      in ''
        ${cu}/mkdir -p ${efi}/EFI/BOOT
        ${cu}/cp ${efi}/EFI/NixOS-boot/grubx64.efi ${efi}/EFI/BOOT/BOOTX64.EFI
        ${cu}/rm -rf ${efi}/loader ${efi}/EFI/systemd ${efi}/EFI/nixos
      '';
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

  # Pulizia settimanale: tiene le ultime 5 versioni del sistema (impostazioni.nix; per tornare
  # indietro dal menu di avvio) e cancella il resto che non serve più; poi
  # rifà il menu di avvio, così non mostra versioni cancellate
  nix.gc = {
    automatic = true;
    dates = "weekly";
  };
  systemd.services.nix-gc.serviceConfig = {
    ExecStartPre = "${config.nix.package}/bin/nix-env -p /nix/var/nix/profiles/system --delete-generations +${toString imp.aggiornamenti.versioni}";
    ExecStartPost = "/nix/var/nix/profiles/system/bin/switch-to-configuration boot";
  };

  nixpkgs.config.allowUnfree = true;

  # Si imposta in impostazioni.nix
  system.stateVersion = imp.stateVersion;
}
