{ lib, imp, ... }:

# Dischi NTFS (es. secondo SSD o HDD condivisi con Windows): lettura e
# scrittura. La partizione di Windows si nasconde con partizioniNascoste
# in impostazioni.nix: non compare nel file manager e non viene montata.
# Se un disco NTFS risulta in sola lettura: su Windows disattiva
# "Avvio rapido" (Opzioni risparmio energia), che lascia i dischi bloccati.
{
  boot.supportedFilesystems = [ "ntfs" ];
  services.udisks2.enable = true;

  services.udev.extraRules = lib.concatMapStrings (uuid: ''
    ENV{ID_FS_UUID}=="${uuid}", ENV{UDISKS_IGNORE}="1"
  '') imp.partizioniNascoste;
}
