{ config, pkgs, ... }:

# Avvio: menu GRUB per scegliere tra NixOS e Windows.
# Le versioni precedenti del sistema compaiono in "NixOS - All
# configurations" (vedi README, "Se il PC non parte dopo un aggiornamento").
{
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
}
